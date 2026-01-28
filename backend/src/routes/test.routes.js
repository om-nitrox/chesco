const express = require("express");
const router = express.Router();
const { analyzeGame } = require("../services/stockfish.service");

router.get("/stockfish-test", async (req, res) => {
  const pgn = `
  1. e4 e5 2. Nf3 Nc6 3. Bb5 a6
  `;

  const result = await analyzeGame(pgn);
  res.json(result);
});

module.exports = router;
