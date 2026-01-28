const express = require("express");
const router = express.Router();
const { buildDailyDrill } = require("../services/drill.service");
const DailyDrill = require("../models/DailyDrill");

// generate today drill
router.post("/generate/:userId", async (req, res) => {
  try {
    const drill = await buildDailyDrill(req.params.userId);

    if (!drill) {
      return res.json({
        message: "Drill not created",
        reason: "Check logs (user/games/drill already exists)",
      });
    }

    res.json({
      message: "Daily drill generated",
      drill,
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Drill generation failed" });
  }
});


// get today drill
router.get("/today/:userId", async (req, res) => {
  const today = new Date().toISOString().split("T")[0];
  const drill = await DailyDrill.findOne({
    userId: req.params.userId,
    date: today,
  });
  res.json(drill);
});

const { updateStreak } = require("../services/streak.service");

router.post("/complete/:drillId", async (req, res) => {
  try {
    const drill = await DailyDrill.findById(req.params.drillId);
    if (!drill) {
      return res.status(404).json({ message: "Drill not found" });
    }

    if (drill.completed) {
      return res.json({ message: "Drill already completed" });
    }

    drill.completed = true;
    await drill.save();

    const user = await updateStreak(drill.userId);

    res.json({
      message: "Drill completed",
      currentStreak: user.currentStreak,
      longestStreak: user.longestStreak,
    });

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Failed to complete drill" });
  }
});


module.exports = router;
