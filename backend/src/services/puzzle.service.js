const MoveAnalysis = require("../models/MoveAnalysis");
const Puzzle = require("../models/Puzzle");
const Game = require("../models/Game");
const { getBestMoveFromFen } = require("./stockfish.service");

/**
 * Generate puzzles from user's own games (BLUNDER / MISTAKE)
 * These are REAL positions from user's last games
 */
async function generatePuzzlesFromGame(gameId) {
  const game = await Game.findById(gameId);
  if (!game) return;

  const badMoves = await MoveAnalysis.find({
    gameId,
    classification: { $in: ["BLUNDER", "MISTAKE"] },
  }).sort({ evalDrop: -1 });

  for (const move of badMoves) {
    const exists = await Puzzle.findOne({
      gameId,
      fen: move.fenBefore,
    });
    if (exists) continue;

    const bestMove = await getBestMoveFromFen(move.fenBefore);

    await Puzzle.create({
      userId: game.userId,
      gameId,
      fen: move.fenBefore,
      solutionMove: bestMove,
      classification: move.classification,
      phase: move.phase, // 🔥 IMPORTANT
      source: "USER_GAME",
    });
  }
}

/**
 * Fetch rating-based puzzles (MVP STUB)
 * Later: replace with lichess / chess.com puzzle API
 */
async function getRatingBasedPuzzles({
  userId,
  rating,
  count,
}) {
  /**
   * MVP STRATEGY:
   * - Create virtual puzzle references
   * - Frontend / later service resolves them
   */

  const puzzles = [];

  for (let i = 0; i < count; i++) {
    puzzles.push({
      _id: `RATING_${rating}_${i + 1}`,
      source: "RATING",
      rating,
    });
  }

  return puzzles;
}

module.exports = {
  generatePuzzlesFromGame,
  getRatingBasedPuzzles,
};
