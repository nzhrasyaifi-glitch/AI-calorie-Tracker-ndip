
const express = require("express");
const router = express.Router();

const { verifyToken } = require("../middleware/auth.middleware");

const {
  getDailyTarget,
  createDailyTarget,
  updateDailyTarget,
} = require("../services/daily-target.service");

// GET: Membaca target harian
router.get("/", verifyToken, async (req, res) => {
  try {
    const { date } = req.query;

    const result = await getDailyTarget(req.user.uid, date);

    if (!result) {
      return res.status(404).json({
        success: false,
        message: "Target harian tidak ditemukan",
      });
    }

    return res.status(200).json({
      success: true,
      message: "Target harian berhasil ditemukan",
      data: result,
    });
  } catch (error) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
});

// POST: Membuat target harian
router.post("/", verifyToken, async (req, res) => {
  try {
    const { date, ...targetData } = req.body;

    const result = await createDailyTarget(
      req.user.uid,
      date,
      targetData
    );

    return res.status(201).json({
      success: true,
      message: "Target harian berhasil dibuat",
      data: result,
    });
  } catch (error) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
});

// PATCH: Memperbarui target harian
router.patch("/", verifyToken, async (req, res) => {
  try {
    const { date, ...updates } = req.body;

    const result = await updateDailyTarget(
      req.user.uid,
      date,
      updates
    );

    return res.status(200).json({
      success: true,
      message: "Target harian berhasil diperbarui",
      data: result,
    });
  } catch (error) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
});

module.exports = router;
