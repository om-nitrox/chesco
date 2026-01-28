const mongoose = require("mongoose");

const explanationSchema = new mongoose.Schema(
  {
    summary: { type: String },

    goodMoves: [{ type: String }], // what the move does well
    threats: [{ type: String }],   // threats created / missed
    plans: [{ type: String }],     // long-term ideas
    concepts: [{ type: String }],  // chess concepts involved
  },
  { _id: false }
);

const moveAnalysisSchema = new mongoose.Schema(
  {
    gameId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Game",
      required: true,
    },

    // =========================
    // ♟️ MOVE INFO
    // =========================
    moveNumber: Number,

    // SAN notation (for text / UI)
    playedMove: String, // e.g. "Nf3", "O-O", "exd5"

    // 🔥 NEW (FOR ARROWS)
    fromSquare: {
      type: String, // e.g. "g1"
      default: null,
    },
    toSquare: {
      type: String, // e.g. "f3"
      default: null,
    },

    // Engine best move (UCI)
    bestMove: String,

    // =========================
    // 📊 EVALUATION
    // =========================
    evalBefore: Number,
    evalAfter: Number,
    evalDrop: Number,

    classification: {
      type: String,
      enum: ["BEST", "INACCURACY", "MISTAKE", "BLUNDER"],
      required: true,
    },

    phase: {
      type: String,
      enum: ["OPENING", "MIDDLEGAME", "ENDGAME"],
    },

    // =========================
    // ♟️ BOARD STATES
    // =========================
    fenBefore: String,
    fenAfter: String,

    // =========================
    // 🧠 AI COACH EXPLANATION
    // =========================
    explanation: explanationSchema,

    explanationGenerated: {
      type: Boolean,
      default: false,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model("MoveAnalysis", moveAnalysisSchema);
