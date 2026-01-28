const express = require("express");
const router = express.Router();
const Puzzle = require("../models/Puzzle");

router.post("/solve/:puzzleId", async (req, res) => {
  const { move } = req.body;
  const puzzle = await Puzzle.findById(req.params.puzzleId);

  if (!puzzle) return res.status(404).json({ error: "Puzzle not found" });

  const correct = move === puzzle.solutionMove;

  if (correct) {
    puzzle.solved = true;
    await puzzle.save();
  }

  res.json({ correct });
});

router.get("/user/:userId", async (req, res) => {
  const puzzles = await Puzzle.find({ userId: req.params.userId });
  res.json(puzzles);
});

module.exports = router;
