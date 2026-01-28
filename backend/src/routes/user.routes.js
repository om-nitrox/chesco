const express = require("express");
const router = express.Router();
const User = require("../models/User");

// CREATE / FETCH user by chess.com username
router.post("/create", async (req, res) => {
  try {
    let { chessComUsername } = req.body;

    if (!chessComUsername) {
      return res.status(400).json({ error: "chessComUsername required" });
    }

    chessComUsername = chessComUsername.trim().toLowerCase();

    let user = await User.findOne({ chessComUsername });
    if (user) {
      return res.json(user);
    }

    user = await User.create({ chessComUsername });
    res.json(user);

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "User creation failed" });
  }
});

// GET user by id
router.get("/:userId", async (req, res) => {
  try {
    const user = await User.findById(req.params.userId);

    if (!user) {
      return res.status(404).json({ error: "User not found" });
    }

    res.json(user);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Failed to fetch user" });
  }
});

module.exports = router;
