const mongoose = require("mongoose");

/**
 * Insight schema (used by OPENING / MIDDLEGAME / ENDGAME)
 */
const insightSchema = new mongoose.Schema(
  {
    fen: {
      type: String,
      required: true,
    },
    explanation: {
      type: String,
      required: true,
    },
    classification: {
      type: String, // BLUNDER / MISTAKE / INFO
    },
    moveNumber: Number,
  },
  { _id: false }
);

/**
 * Section schema
 */
const sectionSchema = new mongoose.Schema(
  {
    type: {
      type: String,
      enum: ["PUZZLES", "OPENING", "MIDDLEGAME", "ENDGAME"],
      required: true,
    },

    time: {
      type: Number, // minutes
      required: true,
    },

    // 🧩 ONLY FOR PUZZLES
    puzzles: {
      total: Number,
      fromUserGames: Number,
      fromRating: Number,
      ids: [String],
    },

    // 📘 FOR OPENING / MIDDLEGAME / ENDGAME
    insights: [insightSchema],

    // related games (for reference / future drill expansion)
    gameIds: [
      {
        type: mongoose.Schema.Types.ObjectId,
        ref: "Game",
      },
    ],
  },
  { _id: false }
);

/**
 * Daily Drill schema
 */
const dailyDrillSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },

    date: {
      type: String, // YYYY-MM-DD
      required: true,
      index: true,
    },

    totalTime: {
      type: Number, // minutes
      required: true,
    },

    sections: [sectionSchema],

    completed: {
      type: Boolean,
      default: false,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model("DailyDrill", dailyDrillSchema);
