const mongoose = require("mongoose");

const userSchema = new mongoose.Schema(
  {
    chessComUsername: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
    },

    coachType: {
      type: String,
      enum: ["STRICT", "FRIENDLY", "ROASTER"],
      default: "FRIENDLY",
    },

    dailyDrillTime: {
      type: Number,
      enum: [15, 30, 60],
      default: 30,
    },

    dailyAnalysisTime: {
      type: String,
      default: "07:00",
    },

    chessRating: {
      blitz: Number,
      rapid: Number,
      bullet: Number,
    },

    currentStreak: { type: Number, default: 0 },
    longestStreak: { type: Number, default: 0 },
    lastCompletedDate: { type: String, default: null },

    /**
     * ===============================
     * 🔥 AI BACKFILL PROGRESS FIELDS
     * ===============================
     */

    aiBackfillStatus: {
      type: String,
      enum: ["idle", "running", "done"],
      default: "idle",
    },

    /**
     * Stores last processed MoveAnalysis _id
     * Allows resume without reprocessing
     */
    aiBackfillCursor: {
      type: mongoose.Schema.Types.ObjectId,
      default: null,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model("User", userSchema);
