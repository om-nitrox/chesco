require("dotenv").config();
const app = require("./src/app");
const connectDB = require("./src/config/db");
const { startScheduler } = require("./src/services/scheduler.service");

connectDB();
startScheduler();



const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});

