const express = require("express");
const router = express.Router();

const Game = require("../models/Game");

const MoveAnalysis = require("../models/MoveAnalysis");
const { analyzeGame } = require("../services/stockfish.service");


// TEST ROUTE
router.get("/test", (req, res) => {
  res.send("ANALYSIS ROUTE WORKING");
});

// ANALYZE GAME
router.post("/analyze/:gameId", async (req, res) => {
  try {
    const game = await Game.findById(req.params.gameId);
    console.log("Analyzing game:", game?._id);

    if (!game) {
      return res.status(404).json({ message: "Game not found" });
    }

    const analysisResults = await analyzeGame(game.pgn);

    // remove old analysis
    await MoveAnalysis.deleteMany({ gameId: game._id });

    for (const move of analysisResults) {
      await MoveAnalysis.create({
        ...move,
        gameId: game._id,
      });
    }

    game.analyzed = true;
    await game.save();

    res.json({
      message: "Game analyzed",
      movesAnalyzed: analysisResults.length,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Game analysis failed" });
  }
});

// GET USER GAMES
router.get("/games/:userId", async (req, res) => {
  try {
    const games = await Game.find({ userId: req.params.userId })
      .sort({ createdAt: -1 })
      .limit(10);

    res.json(games);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Failed to fetch games" });
  }
});

// ✅ GET ANALYZED MOVES (FIXED SORT)
router.get("/moves/:gameId", async (req, res) => {
  try {
    const moves = await MoveAnalysis.find({
      gameId: req.params.gameId,
    }).sort({ moveNumber: 1 }); // 🔥 FIX HERE

    res.json(moves);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Failed to fetch moves" });
  }
});

module.exports = router;
