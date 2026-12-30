const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createWeightHistory,
  getWeightHistory,
  updateWeightHistory,
  deleteWeightHistory,
} = require("../services/weight-history.service");

router.get("/", verifyToken, async (req, res) => {
  try {
    const data = await getWeightHistory(req.user.uid);
    res.status(200).json({ success: true, data });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.post("/", verifyToken, async (req, res) => {
  try {
    const data = await createWeightHistory(req.user.uid, req.body);
    res.status(201).json({
      success: true,
      message: "Riwayat berat badan berhasil dibuat",
      data,
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.patch("/:weightId", verifyToken, async (req, res) => {
  try {
    const data = await updateWeightHistory(
      req.user.uid,
      req.params.weightId,
      req.body
    );
    res.status(200).json({
      success: true,
      message: "Riwayat berat badan berhasil diperbarui",
      data,
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.delete("/:weightId", verifyToken, async (req, res) => {
  try {
    const data = await deleteWeightHistory(
      req.user.uid,
      req.params.weightId
    );
    res.status(200).json(data);
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

module.exports = router;