const express = require("express");
const router = express.Router();

const MoveAnalysis = require("../models/MoveAnalysis");
const Game = require("../models/Game");
const User = require("../models/User");

const { generateExplanation } = require("../services/coach.service");

/**
 * ===============================
 * POST /coach/explain-move
 * (on-demand, cached, light)
 * ===============================
 */
router.post("/explain-move", async (req, res) => {
  try {
    const { moveId } = req.body;

    if (!moveId) {
      return res.status(400).json({ error: "moveId is required" });
    }

    const move = await MoveAnalysis.findById(moveId);
    if (!move) {
      return res.status(404).json({ error: "Move not found" });
    }

    if (move.explanation && typeof move.explanation === "object") {
      return res.json(move.explanation);
    }

    const game = await Game.findById(move.gameId);
    const user = await User.findById(game.userId);

    const explanation = await generateExplanation({
      fen: move.fenBefore,
      playedMove: move.playedMove,
      bestMove: move.bestMove,
      evalBefore: move.evalBefore,
      evalAfter: move.evalAfter,
      classification: move.classification,
      coachType: user.coachType,
    });

    move.explanation = explanation;
    await move.save();

    res.json(explanation);
  } catch (err) {
    console.error("❌ Explain move error:", err);
    res.status(500).json({ error: "Failed to generate explanation" });
  }
});

/**
 * ==========================================
 * 🔥 POST /coach/backfill-explanations/:userId
 * TRIGGER ONLY (NO AI WORK HERE)
 * ==========================================
 */
router.post("/backfill-explanations/:userId", async (req, res) => {
  try {
    const { userId } = req.params;

    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({ error: "User not found" });
    }

    if (user.aiBackfillStatus === "running") {
      return res.json({
        message: "Backfill already running",
        status: user.aiBackfillStatus,
      });
    }

    user.aiBackfillStatus = "running";
    user.aiBackfillCursor = null;
    await user.save();

    res.json({
      message: "AI backfill started in background",
      status: "running",
    });
  } catch (err) {
    console.error("❌ Backfill trigger error:", err);
    res.status(500).json({ error: "Failed to start backfill" });
  }
});

module.exports = router;
