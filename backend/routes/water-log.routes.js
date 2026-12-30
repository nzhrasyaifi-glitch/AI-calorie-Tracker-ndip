const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createWaterLog,
  getWaterLogs,
  updateWaterLog,
  deleteWaterLog,
} = require("../services/water-log.service");

router.get("/", verifyToken, async (req, res) => {
  try {
    const data = await getWaterLogs(req.user.uid);
    res.status(200).json({ success: true, data });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.post("/", verifyToken, async (req, res) => {
  try {
    const data = await createWaterLog(req.user.uid, req.body);
    res.status(201).json({
      success: true,
      message: "Catatan konsumsi air berhasil dibuat",
      data,
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.patch("/:waterLogId", verifyToken, async (req, res) => {
  try {
    const data = await updateWaterLog(
      req.user.uid,
      req.params.waterLogId,
      req.body
    );
    res.status(200).json({
      success: true,
      message: "Catatan konsumsi air berhasil diperbarui",
      data,
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.delete("/:waterLogId", verifyToken, async (req, res) => {
  try {
    const data = await deleteWaterLog(
      req.user.uid,
      req.params.waterLogId
    );
    res.status(200).json(data);
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

module.exports = router;