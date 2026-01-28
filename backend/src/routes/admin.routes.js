const express = require("express");
const router = express.Router();

const User = require("../models/User");
const Game = require("../models/Game");
const MoveAnalysis = require("../models/MoveAnalysis");

/**
 * ==========================================
 * 🔥 DEV ONLY — RESET ALL GAMES & AI DATA
 * POST /admin/reset-games/:userId
 *
 * - Deletes all games
 * - Deletes all move analysis
 * - Resets AI backfill state
 * ==========================================
 */
router.post("/reset-games/:userId", async (req, res) => {
  try {
    const { userId } = req.params;

    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({ error: "User not found" });
    }

    // 1️⃣ Find all games
    const games = await Game.find({ userId });

    const gameIds = games.map((g) => g._id);

    // 2️⃣ Delete move analysis
    const deletedMoves = await MoveAnalysis.deleteMany({
      gameId: { $in: gameIds },
    });

    // 3️⃣ Delete games
    const deletedGames = await Game.deleteMany({ userId });

    // 4️⃣ Reset AI backfill flags
    user.aiBackfillStatus = "idle";
    user.aiBackfillCursor = null;
    await user.save();

    res.json({
      message: "All games & AI data reset successfully",
      deletedGames: deletedGames.deletedCount,
      deletedMoves: deletedMoves.deletedCount,
    });
  } catch (err) {
    console.error("❌ Reset games error:", err);
    res.status(500).json({ error: "Reset failed" });
  }
});

module.exports = router;
