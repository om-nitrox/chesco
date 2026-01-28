const express = require("express");
const cors = require("cors");

const app = express();

app.use(cors());
app.use(express.json());

app.use("/api/chesscom", require("./routes/chesscom.routes"));
app.use("/api/test", require("./routes/test.routes"));
app.use("/api/coach", require("./routes/coach.routes"));
app.use("/api/users", require("./routes/user.routes"));
app.use("/api/analysis", require("./routes/analysis.routes"));
app.use("/api/puzzles", require("./routes/puzzle.routes"));
app.use("/api/drills", require("./routes/drill.routes"));
app.use("/api/admin", require("./routes/admin.routes"));





module.exports = app;
