const mongoose = require("mongoose");

const gameSchema = new mongoose.Schema({
  userId: { type: mongoose.Schema.Types.ObjectId, ref: "User" },

  chessComGameId: { type: String, unique: true },

  pgn: String,
  result: String,
  timeControl: String,

  analyzed: { type: Boolean, default: false }

}, { timestamps: true });

module.exports = mongoose.model("Game", gameSchema);
