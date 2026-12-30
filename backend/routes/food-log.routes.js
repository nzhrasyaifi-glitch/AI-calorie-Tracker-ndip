
const express = require("express");
const router = express.Router();

const { verifyToken } = require("../middleware/auth.middleware");

const {
  createFoodLog,
  getFoodLogs,
  updateFoodLog,
  deleteFoodLog,
} = require("../services/food-log.service");

// Mengubah tanggal dari JSON menjadi JavaScript Date
function normalizeConsumedAt(data) {
  const normalized = { ...data };

  if (typeof normalized.consumedAt === "string") {
    const date = new Date(normalized.consumedAt);

    if (Number.isNaN(date.getTime())) {
      throw new Error("Format consumedAt tidak valid");
    }

    normalized.consumedAt = date;
  }

  return normalized;
}

// MEMBACA FOOD LOG
router.get("/", verifyToken, async (req, res) => {
  try {
    const result = await getFoodLogs(req.user.uid);

    res.status(200).json({
      success: true,
      data: result,
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message,
    });
  }
});

// MEMBUAT FOOD LOG MANUAL
router.post("/", verifyToken, async (req, res) => {
  try {
    const foodData = normalizeConsumedAt(req.body);
    const result = await createFoodLog(req.user.uid, foodData);

    res.status(201).json({
      success: true,
      message: "Food log berhasil dibuat",
      data: result,
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message,
    });
  }
});

// MEMPERBARUI FOOD LOG
router.patch("/:logId", verifyToken, async (req, res) => {
  try {
    const updates = normalizeConsumedAt(req.body);

    const result = await updateFoodLog(
      req.user.uid,
      req.params.logId,
      updates
    );

    res.status(200).json({
      success: true,
      message: "Food log berhasil diperbarui",
      data: result,
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message,
    });
  }
});

// MENGHAPUS FOOD LOG
router.delete("/:logId", verifyToken, async (req, res) => {
  try {
    const result = await deleteFoodLog(
      req.user.uid,
      req.params.logId
    );

    res.status(200).json(result);
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message,
    });
  }
});

module.exports = router;
