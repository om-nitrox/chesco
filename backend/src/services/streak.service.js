const User = require("../models/User");

function today() {
  return new Date().toISOString().split("T")[0];
}

function yesterday() {
  const d = new Date();
  d.setDate(d.getDate() - 1);
  return d.toISOString().split("T")[0];
}

async function updateStreak(userId) {
  const user = await User.findById(userId);
  if (!user) return;

  const todayDate = today();
  const lastDate = user.lastCompletedDate;

  // first ever completion
  if (!lastDate) {
    user.currentStreak = 1;
  }
  // continued streak
  else if (lastDate === yesterday()) {
    user.currentStreak += 1;
  }
  // completed again same day (do nothing)
  else if (lastDate === todayDate) {
    return user;
  }
  // missed a day → reset
  else {
    user.currentStreak = 1;
  }

  // update longest streak
  if (user.currentStreak > user.longestStreak) {
    user.longestStreak = user.currentStreak;
  }

  user.lastCompletedDate = todayDate;
  await user.save();

  return user;
}

module.exports = { updateStreak };
