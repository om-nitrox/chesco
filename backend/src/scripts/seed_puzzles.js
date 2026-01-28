const mongoose = require("mongoose");
const Puzzle = require("../models/Puzzle");
const User = require("../models/User");


async function seedPuzzles() {
  await mongoose.connect("mongodb://localhost:27017/chessapp");

  const user = await User.findOne(); // first user
  if (!user) {
    console.log("No user found");
    return;
  }

  const puzzles = [
    {
      userId: user._id,
      source: "USER_GAME",
      phase: "MIDDLEGAME",
      fen: "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/2N5/PPPP1PPP/R1BQKBNR w KQkq - 2 3",
      solutionMove: "Ng1f3",
      classification: "MISTAKE",
    },
    {
      userId: user._id,
      source: "USER_GAME",
      phase: "MIDDLEGAME",
      fen: "rnbqkbnr/pppp1ppp/8/4p3/3PP3/8/PPP2PPP/RNBQKBNR b KQkq - 0 2",
      solutionMove: "exd4",
      classification: "BLUNDER",
    },
    {
      userId: user._id,
      source: "USER_GAME",
      phase: "ENDGAME",
      fen: "8/8/8/4k3/4P3/4K3/8/8 w - - 0 1",
      solutionMove: "Ke3",
      classification: "MISTAKE",
    },
  ];

  await Puzzle.insertMany(puzzles);
  console.log("✅ Sample puzzles inserted");

  process.exit();
}

seedPuzzles();
