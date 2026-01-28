const express = require("express");
const router = express.Router();

const Game = require("../models/Game");
const User = require("../models/User");
const MoveAnalysis = require("../models/MoveAnalysis");

const { analyzeGame } = require("../services/stockfish.service");
const { getLastNGames } = require("../services/chesscom.service");
const { generateExplanation } = require("../services/coach.service");

/**
 * 🔄 Import & Sync last 10 games from chess.com
 * - Detect new games
 * - Delete old games
 * - Analyze ONLY new games
 * - Generate Gemini explanation per move
 */
router.post("/import/:userId", async (req, res) => {
  try {
    const user = await User.findById(req.params.userId);
    if (!user || !user.chessComUsername) {
      return res.status(404).json({
        message: "User or chess.com username not found",
      });
    }

    // 1️⃣ Fetch last 10 games from chess.com
    const latestGames = await getLastNGames(
      user.chessComUsername,
      10
    );

    const latestGameIds = latestGames.map((g) => g.gameId);

    // 2️⃣ DELETE games not in last 10
    const oldGames = await Game.find({
      userId: user._id,
      chessComGameId: { $nin: latestGameIds },
    });

    for (const old of oldGames) {
      await MoveAnalysis.deleteMany({ gameId: old._id });
      await Game.deleteOne({ _id: old._id });
    }

    let importedGames = 0;
    let analyzedGames = 0;

    // 3️⃣ Process each latest game
    for (const g of latestGames) {
      let game = await Game.findOne({
        userId: user._id,
        chessComGameId: g.gameId,
      });

      // 3a️⃣ New game → save
      if (!game) {
        game = await Game.create({
          userId: user._id,
          chessComGameId: g.gameId,
          pgn: g.pgn,
          result: `${g.white.result} / ${g.black.result}`,
          timeControl: g.timeControl,
          analyzed: false,
        });
        importedGames++;
      }

      // 3b️⃣ Analyze ONLY if not analyzed
      if (!game.analyzed) {
        try {
          // safety cleanup
          await MoveAnalysis.deleteMany({ gameId: game._id });

          // Stockfish analysis
          const analysisResults = await analyzeGame(game.pgn);

          // For EACH move → save + Gemini explanation
          for (const move of analysisResults) {
            let explanation = null;

            try {
              explanation = await generateExplanation({
                fen: move.fenBefore,
                playedMove: move.playedMove,
                bestMove: move.bestMove,
                evalBefore: move.evalBefore,
                evalAfter: move.evalAfter,
                classification: move.classification,
                coachType: user.coachType,
              });
            } catch (e) {
              console.error(
                "❌ Explanation failed for move",
                move.playedMove
              );
            }

            await MoveAnalysis.create({
              ...move,
              gameId: game._id,
              explanation,
            });
          }

          game.analyzed = true;
          await game.save();
          analyzedGames++;
        } catch (err) {
          console.error(
            "❌ Analysis failed for game",
            game._id,
            err
          );
        }
      }
    }

    res.json({
      message: "Chess.com sync complete",
      importedGames,
      analyzedGames,
      totalGames: latestGames.length,
      deletedGames: oldGames.length,
    });
  } catch (err) {
    console.error("❌ Import error:", err);
    res.status(500).json({ error: "Import failed" });
  }
});

module.exports = router;
