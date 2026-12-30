const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createRecommendation,
  getRecommendations,
  getRecommendationById,
  deleteRecommendation,
} = require("../services/recommendation.service");

router.get("/", verifyToken, async (req, res) => {
  try {
    const data = await getRecommendations(req.user.uid);
    res.status(200).json({ success: true, data });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.get("/:recommendationId", verifyToken, async (req, res) => {
  try {
    const data = await getRecommendationById(
      req.user.uid,
      req.params.recommendationId
    );

    if (!data) {
      return res.status(404).json({
        success: false,
        message: "Rekomendasi tidak ditemukan",
      });
    }

    res.status(200).json({ success: true, data });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.post("/", verifyToken, async (req, res) => {
  try {
    const data = await createRecommendation(req.user.uid, req.body);
    res.status(201).json({
      success: true,
      message: "Rekomendasi berhasil dibuat",
      data,
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.delete("/:recommendationId", verifyToken, async (req, res) => {
  try {
    const data = await deleteRecommendation(
      req.user.uid,
      req.params.recommendationId
    );
    res.status(200).json(data);
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

module.exports = router;