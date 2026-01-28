const mongoose = require("mongoose");

const puzzleSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },

    /**
     * Game reference
     * - Present for USER_GAME puzzles
     * - Null for RATING puzzles
     */
    gameId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Game",
      default: null,
    },

    /**
     * Source of puzzle
     */
    source: {
      type: String,
      enum: ["USER_GAME", "RATING"],
      default: "USER_GAME",
      index: true,
    },

    /**
     * Phase of game
     */
    phase: {
      type: String,
      enum: ["OPENING", "MIDDLEGAME", "ENDGAME"],
      index: true,
    },

    /**
     * FEN position
     */
    fen: {
      type: String,
      required: true,
    },

    /**
     * Correct move
     */
    solutionMove: {
      type: String,
      required: true,
    },

    /**
     * Classification (only for USER_GAME)
     */
    classification: {
      type: String,
      enum: ["BLUNDER", "MISTAKE"],
    },

    /**
     * Optional theme
     */
    theme: {
      type: String, // fork, pin, mate, tactic
      default: "TACTIC",
    },

    /**
     * Rating target (for RATING puzzles)
     */
    targetRating: {
      type: Number,
      default: null,
      index: true,
    },

    /**
     * Solve status (per user)
     */
    solved: {
      type: Boolean,
      default: false,
    },
  },
  { timestamps: true }
);

// 🔒 Prevent duplicate USER_GAME puzzles
puzzleSchema.index(
  { gameId: 1, fen: 1 },
  {
    unique: true,
    partialFilterExpression: {
      source: "USER_GAME",
    },
  }
);

module.exports = mongoose.model("Puzzle", puzzleSchema);
