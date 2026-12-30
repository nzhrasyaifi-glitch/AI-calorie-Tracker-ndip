// LOAD ENVIRONMENT VARIABLES
require("dotenv").config();

const express = require("express");
const cors = require("cors");

const { verifyToken } = require("./middleware/auth.middleware");

const userRoutes = require("./routes/user.routes");
const dailyTargetRoutes = require("./routes/daily-target.routes");
const dailySummaryRoutes = require("./routes/daily-summary.routes");
const foodLogRoutes = require("./routes/food-log.routes");
const weightHistoryRoutes = require("./routes/weight-history.routes");
const waterLogRoutes = require("./routes/water-log.routes");
const mealPlanRoutes = require("./routes/meal-plan.routes");
const aiResultRoutes = require("./routes/ai-result.routes");
const recommendationRoutes = require("./routes/recommendation.routes");
const uploadRoutes = require("./routes/upload.routes");

const app = express();
const PORT = 3000;

// MIDDLEWARE
app.use(cors());
app.use(express.json());

// ROOT
app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "AI Calorie Tracker Backend API aktif",
  });
});

// AUTH VERIFICATION
app.get("/api/auth/verify", verifyToken, (req, res) => {
  res.json({
    success: true,
    message: "Autentikasi berhasil",
    user: req.user,
  });
});

// USER PROFILE
app.use("/api/users/profile", userRoutes);

// DAILY TARGET
app.use("/api/daily-target", dailyTargetRoutes);

// DAILY SUMMARY
app.use("/api/daily-summary", dailySummaryRoutes);

// FOOD LOG
app.use("/api/food-logs", foodLogRoutes);

// WEIGHT HISTORY
app.use("/api/weight-history", weightHistoryRoutes);

// WATER LOG
app.use("/api/water-logs", waterLogRoutes);

// MEAL PLAN
app.use("/api/meal-plans", mealPlanRoutes);

// AI RESULTS
app.use("/api/ai-results", aiResultRoutes);

// RECOMMENDATIONS
app.use("/api/recommendations", recommendationRoutes);

// IMAGE UPLOAD
app.use("/api/uploads", uploadRoutes);

// SERVER
app.listen(PORT, "0.0.0.0", () => {
  console.log(`Server berjalan di http://0.0.0.0:${PORT}`);
});