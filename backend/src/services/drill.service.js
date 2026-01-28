const DailyDrill = require("../models/DailyDrill");
const Game = require("../models/Game");
const Puzzle = require("../models/Puzzle");
const User = require("../models/User");
const { analyzeGame } = require("./stockfish.service");
const MoveAnalysis = require("../models/MoveAnalysis");
const { getRatingBasedPuzzles } = require("./puzzle.service");

const PUZZLE_TIME_RATIO = 0.6; // 60% time for puzzles
const PUZZLE_SECONDS = 60;     // 1 puzzle = 60 sec
const USER_GAME_RATIO = 0.6;   // 60% puzzles from user games

function today() {
  return new Date().toISOString().split("T")[0];
}

async function buildDailyDrill(userId) {
  const user = await User.findById(userId);
  if (!user) return;

  const drillDate = today();

  // 🚫 Prevent duplicate drill
  const existing = await DailyDrill.findOne({ userId, date: drillDate });
  if (existing) return existing;

  // ✅ Fetch last 10 games
  const games = await Game.find({ userId })
    .sort({ createdAt: -1 })
    .limit(10);

  if (!games.length) return;

  // ✅ Ensure analysis exists
  for (const game of games) {
    if (!game.analyzed) {
      const analysis = await analyzeGame(game.pgn);

      await MoveAnalysis.deleteMany({ gameId: game._id });
      for (const move of analysis) {
        await MoveAnalysis.create({ ...move, gameId: game._id });
      }

      game.analyzed = true;
      await game.save();
    }
  }

  const totalTime = user.dailyDrillTime;

  // 🧮 Puzzle calculations
  const puzzleTime = Math.floor(totalTime * PUZZLE_TIME_RATIO);
  const totalPuzzles = puzzleTime; // 1 puzzle = 1 min

  const userGamePuzzleCount = Math.round(totalPuzzles * USER_GAME_RATIO);
  const ratingPuzzleCount = totalPuzzles - userGamePuzzleCount;

  // 🎯 USER GAME PUZZLES
  const userGamePuzzles = await Puzzle.find({
    gameId: { $in: games.map(g => g._id) },
    source: "USER_GAME",
  })
    .sort({ createdAt: -1 })
    .limit(userGamePuzzleCount);

  const userGamePuzzleIds = userGamePuzzles.map(p => p._id.toString());

  // 🎯 RATING BASED PUZZLES
  const baseRating =
    user.chessRating?.rapid ??
    user.chessRating?.blitz ??
    user.chessRating?.bullet ??
    1200;

  const ratingPuzzles = await getRatingBasedPuzzles({
    userId,
    rating: baseRating,
    count: ratingPuzzleCount,
  });

  const ratingPuzzleIds = ratingPuzzles.map(p => p._id.toString());

  // 🔍 Build insights helper
  async function buildInsights(phase, limit = 2) {
    const moves = await MoveAnalysis.find({
      gameId: { $in: games.map(g => g._id) },
      phase,
      classification: { $in: ["BLUNDER", "MISTAKE"] },
    })
      .sort({ evalDrop: -1 })
      .limit(limit);

    return moves.map(m => ({
      fen: m.fenBefore,
      explanation:
        phase === "OPENING"
          ? "Opening phase me development / principles ka violation hua."
          : phase === "MIDDLEGAME"
          ? "Yahan opponent ka threat ya tactical idea miss hua."
          : "Endgame me technique ya king activity weak thi.",
      classification: m.classification,
      moveNumber: m.moveNumber,
    }));
  }

  // 🧩 Build sections
  const sections = [];

  // === PUZZLES
  sections.push({
    type: "PUZZLES",
    time: puzzleTime,
    puzzles: {
      total: totalPuzzles,
      fromUserGames: userGamePuzzleIds.length,
      fromRating: ratingPuzzleIds.length,
      ids: [...userGamePuzzleIds, ...ratingPuzzleIds],
    },
  });

  // === OPENING
  sections.push({
    type: "OPENING",
    time: Math.floor(totalTime * 0.2),
    insights: await buildInsights("OPENING"),
    gameIds: games.map(g => g._id),
  });

  // === MIDDLEGAME
  sections.push({
    type: "MIDDLEGAME",
    time: Math.floor(totalTime * 0.15),
    insights: await buildInsights("MIDDLEGAME"),
    gameIds: games.map(g => g._id),
  });

  // === ENDGAME (remaining time)
  const usedTime = sections.reduce((s, x) => s + x.time, 0);
  sections.push({
    type: "ENDGAME",
    time: totalTime - usedTime,
    insights: await buildInsights("ENDGAME", 1),
    gameIds: games.map(g => g._id),
  });

  // 💾 Save drill
  const drill = await DailyDrill.create({
    userId,
    date: drillDate,
    totalTime,
    sections,
  });

  return drill;
}

module.exports = { buildDailyDrill };
