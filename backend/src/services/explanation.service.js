const MoveAnalysis = require("../models/MoveAnalysis");
const User = require("../models/User");
const { buildPrompt } = require("./coach.service");
const { callLLM } = require("./llm.client");

async function generateExplanations(gameId) {
  const moves = await MoveAnalysis.find({ gameId });
  if (!moves.length) return;

  // get user (via game → userId if needed)
  // simplified: assume same coachType for all
  const user = await User.findById(moves[0].gameId.userId).catch(() => null);
  const coachType = user?.coachType || "FRIENDLY";

  for (let move of moves) {
    if (move.explanation) continue;

    const prompt = buildPrompt({
      fen: move.fenBefore,
      playedMove: move.playedMove,
      bestMove: move.bestMove,
      evalBefore: move.evalBefore,
      evalAfter: move.evalAfter,
      classification: move.classification,
      coachType,
    });

    const explanation = await callLLM(prompt);
    move.explanation = explanation;
    await move.save();
  }
}

module.exports = { generateExplanations };
