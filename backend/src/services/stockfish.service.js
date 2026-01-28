const { spawn } = require("child_process");
const { Chess } = require("chess.js");

const STOCKFISH_PATH =
  "D:/chess/stockfish-windows-x86-64-avx2/stockfish/stockfish-windows-x86-64-avx2.exe";

/**
 * Evaluate a position using Stockfish
 */
function evaluatePosition(fen) {
  return new Promise((resolve) => {
    const engine = spawn(STOCKFISH_PATH);

    let evaluation = 0;
    let bestMove = "";

    engine.stdin.write("uci\n");
    engine.stdin.write(`position fen ${fen}\n`);
    engine.stdin.write("go depth 12\n");

    engine.stdout.on("data", (data) => {
      const lines = data.toString().split("\n");

      for (let line of lines) {
        if (line.includes("score cp")) {
          const match = line.match(/score cp (-?\d+)/);
          if (match) {
            evaluation = parseInt(match[1], 10) / 100;
          }
        }

        if (line.startsWith("bestmove")) {
          bestMove = line.split(" ")[1];
          engine.stdin.write("quit\n");
          resolve({ evaluation, bestMove });
        }
      }
    });
  });
}

/**
 * Determine game phase
 */
function determinePhase(chess, moveCount) {
  const pieces = chess.board().flat().filter(Boolean).length;
  if (moveCount <= 12) return "OPENING";
  if (pieces <= 6) return "ENDGAME";
  return "MIDDLEGAME";
}

/**
 * Analyze full game with Stockfish
 * 🔥 NOW STORES fromSquare / toSquare
 */
async function analyzeGame(pgn) {
  const chess = new Chess();
  chess.loadPgn(pgn);

  // 🔥 VERBOSE MOVES (CRITICAL)
  const moves = chess.history({ verbose: true });

  chess.reset();

  const results = [];

  for (let i = 0; i < moves.length; i++) {
    const fenBefore = chess.fen();
    const before = await evaluatePosition(fenBefore);

    // Apply move
    const moveResult = chess.move(moves[i]);

    if (!moveResult) {
      console.error("❌ Failed to apply move:", moves[i]);
      break;
    }

    const fenAfter = chess.fen();
    const after = await evaluatePosition(fenAfter);

    const drop = before.evaluation - after.evaluation;

    let classification = "BEST";
    if (drop > 0.3) classification = "INACCURACY";
    if (drop > 1.0) classification = "MISTAKE";
    if (drop > 2.0) classification = "BLUNDER";

    results.push({
      moveNumber: i + 1,

      // SAN (for UI text)
      playedMove: moves[i].san,

      // 🔥 NEW (FOR ARROWS)
      fromSquare: moves[i].from, // e.g. "g1"
      toSquare: moves[i].to,     // e.g. "f3"

      // Best move from engine (UCI)
      bestMove: before.bestMove,

      evalBefore: before.evaluation,
      evalAfter: after.evaluation,
      evalDrop: drop,
      classification,

      fenBefore,
      fenAfter,

      phase: determinePhase(chess, i + 1),
    });
  }

  return results;
}

/**
 * Get best move for a FEN
 */
async function getBestMoveFromFen(fen) {
  const result = await evaluatePosition(fen);
  return result.bestMove;
}

module.exports = {
  analyzeGame,
  getBestMoveFromFen,
};
