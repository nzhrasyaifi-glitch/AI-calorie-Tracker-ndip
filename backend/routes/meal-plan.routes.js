const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createMealPlan,
  getMealPlans,
  updateMealPlan,
  deleteMealPlan,
} = require("../services/meal-plan.service");

router.get("/", verifyToken, async (req, res) => {
  try {
    const data = await getMealPlans(req.user.uid);
    res.status(200).json({ success: true, data });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.post("/", verifyToken, async (req, res) => {
  try {
    const data = await createMealPlan(req.user.uid, req.body);
    res.status(201).json({
      success: true,
      message: "Meal plan berhasil dibuat",
      data,
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.patch("/:mealPlanId", verifyToken, async (req, res) => {
  try {
    const data = await updateMealPlan(
      req.user.uid,
      req.params.mealPlanId,
      req.body
    );
    res.status(200).json({
      success: true,
      message: "Meal plan berhasil diperbarui",
      data,
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.delete("/:mealPlanId", verifyToken, async (req, res) => {
  try {
    const data = await deleteMealPlan(
      req.user.uid,
      req.params.mealPlanId
    );
    res.status(200).json(data);
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

module.exports = router;
