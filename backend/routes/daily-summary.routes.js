
const express = require("express");
const router = express.Router();

const { verifyToken } = require("../middleware/auth.middleware");

const {
  getDailySummary,
  saveDailySummary,
} = require("../services/daily-summary.service");

// GET: Membaca ringkasan harian
router.get("/", verifyToken, async (req, res) => {
  try {
    const { date } = req.query;

    const result = await getDailySummary(req.user.uid, date);

    if (!result) {
      return res.status(404).json({
        success: false,
        message: "Ringkasan harian tidak ditemukan",
      });
    }

    return res.status(200).json({
      success: true,
      message: "Ringkasan harian berhasil ditemukan",
      data: result,
    });
  } catch (error) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
});

// POST: Membuat atau menyimpan ringkasan harian
router.post("/", verifyToken, async (req, res) => {
  try {
    const { date, ...summaryData } = req.body;

    const result = await saveDailySummary(
      req.user.uid,
      date,
      summaryData
    );

    return res.status(200).json({
      success: true,
      message: "Ringkasan harian berhasil disimpan",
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
