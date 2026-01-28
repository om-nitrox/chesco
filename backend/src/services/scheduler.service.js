const cron = require("node-cron");

const User = require("../models/User");
const Game = require("../models/Game");
const MoveAnalysis = require("../models/MoveAnalysis");

const { getLastNGames, getPlayerStats } = require("./chesscom.service");
const { analyzeGame } = require("./stockfish.service");
const {
  generateExplanation,
  getAIStats,
  resetCycleStats,
} = require("./coach.service");
const { buildDailyDrill } = require("./drill.service");

/**
 * ===============================
 * 🔄 GAME SYNC (NEW GAMES)
 * ===============================
 */
async function syncUserGames(user) {
  const latestGames = await getLastNGames(user.chessComUsername, 10);
  const latestGameIds = latestGames.map((g) => g.gameId);

  // Delete old games
  const oldGames = await Game.find({
    userId: user._id,
    chessComGameId: { $nin: latestGameIds },
  });

  for (const old of oldGames) {
    await MoveAnalysis.deleteMany({ gameId: old._id });
    await Game.deleteOne({ _id: old._id });
  }

  // Process latest games
  for (const g of latestGames) {
    let game = await Game.findOne({
      userId: user._id,
      chessComGameId: g.gameId,
    });

    if (!game) {
      game = await Game.create({
        userId: user._id,
        chessComGameId: g.gameId,
        pgn: g.pgn,
        result: `${g.white.result} / ${g.black.result}`,
        timeControl: g.timeControl,
        analyzed: false,
      });
    }

    if (!game.analyzed) {
      try {
        await MoveAnalysis.deleteMany({ gameId: game._id });

        const analysisResults = await analyzeGame(game.pgn);

        for (const move of analysisResults) {
          await MoveAnalysis.create({
            ...move,
            gameId: game._id,
            explanation: null, // AI later (background)
          });
        }

        game.analyzed = true;
        await game.save();

        console.log(
          `♟️ Game analyzed: ${game.chessComGameId}`
        );
      } catch (err) {
        console.error("❌ Game analysis failed:", err);
      }
    }
  }

  // Update ratings
  const stats = await getPlayerStats(user.chessComUsername);
  user.chessRating = stats;
  await user.save();

  await buildDailyDrill(user._id);
}

/**
 * ===============================
 * 🔥 AI BACKFILL (OLD MOVES)
 * ===============================
 */
async function backfillAIExplanations(user) {
  const BATCH_SIZE = 5;

  const query = {
    $or: [
      { explanation: { $exists: false } },
      { explanation: null },
    ],
  };

  if (user.aiBackfillCursor) {
    query._id = { $gt: user.aiBackfillCursor };
  }

  const moves = await MoveAnalysis.find(query)
    .sort({ _id: 1 })
    .limit(BATCH_SIZE);

  if (moves.length === 0) {
    user.aiBackfillStatus = "done";
    user.aiBackfillCursor = null;
    await user.save();

    console.log(
      `✅ AI backfill completed for user ${user._id}`
    );
    return;
  }

  console.log(
    `🤖 AI backfill batch for user ${user._id}: ${moves.length} moves`
  );

  for (const move of moves) {
    try {
      const explanation = await generateExplanation({
        fen: move.fenBefore,
        playedMove: move.playedMove,
        bestMove: move.bestMove,
        evalBefore: move.evalBefore,
        evalAfter: move.evalAfter,
        classification: move.classification,
        coachType: user.coachType,
      });

      move.explanation = explanation;
      await move.save();

      user.aiBackfillCursor = move._id;
      await user.save();
    } catch (err) {
      console.error(
        "❌ AI backfill failed for move:",
        move._id
      );
    }
  }
}

/**
 * ===============================
 * ⏱️ MAIN SCHEDULER
 * ===============================
 */
function startScheduler() {
  cron.schedule("*/5 * * * *", async () => {
    console.log("\n⏱️ Scheduler tick started");

    // reset per-cycle AI stats
    resetCycleStats();

    try {
      const users = await User.find();

      for (const user of users) {
        if (!user.chessComUsername) continue;

        // 1️⃣ Always sync new games
        await syncUserGames(user);

        // 2️⃣ Backfill AI explanations (slow & safe)
        if (user.aiBackfillStatus === "running") {
          await backfillAIExplanations(user);
        }
      }
    } catch (err) {
      console.error("❌ Scheduler error:", err);
    }

    // 📊 PRINT AI STATS
    const stats = getAIStats();
    console.log("🤖 AI STATS");
    console.log(`- Calls this cycle: ${stats.lastCycleCalls}`);
    console.log(`- Total calls: ${stats.totalCalls}`);
    console.log(`- Success: ${stats.successCalls}`);
    console.log(`- Failed: ${stats.failedCalls}`);
    console.log("⏱️ Scheduler tick finished\n");
  });

  console.log("⏱️ Auto sync + AI backfill scheduler started");
}

module.exports = { startScheduler };
