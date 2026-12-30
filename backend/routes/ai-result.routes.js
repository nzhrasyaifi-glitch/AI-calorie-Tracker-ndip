const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createAIResult,
  getAIResults,
  getAIResultById,
  deleteAIResult,
} = require("../services/ai-result.service");

router.get("/", verifyToken, async (req, res) => {
  try {
    const data = await getAIResults(req.user.uid);
    res.status(200).json({ success: true, data });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.get("/:resultId", verifyToken, async (req, res) => {
  try {
    const data = await getAIResultById(
      req.user.uid,
      req.params.resultId
    );

    if (!data) {
      return res.status(404).json({
        success: false,
        message: "Hasil AI tidak ditemukan",
      });
    }

    res.status(200).json({ success: true, data });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.post("/", verifyToken, async (req, res) => {
  try {
    const data = await createAIResult(req.user.uid, req.body);
    res.status(201).json({
      success: true,
      message: "Hasil AI berhasil disimpan",
      data,
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

router.delete("/:resultId", verifyToken, async (req, res) => {
  try {
    const data = await deleteAIResult(
      req.user.uid,
      req.params.resultId
    );
    res.status(200).json(data);
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

module.exports = router;