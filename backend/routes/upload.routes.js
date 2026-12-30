const express = require("express");

const { verifyToken } = require("../middleware/auth.middleware");
const { uploadFoodImage } = require("../middleware/upload.middleware");
const cloudinary = require("../config/cloudinary");

const router = express.Router();

// UPLOAD FOTO MAKANAN
router.post(
  "/food-image",
  verifyToken,
  uploadFoodImage,
  async (req, res) => {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: "Foto makanan wajib diunggah",
      });
    }

    const {
      CLOUDINARY_CLOUD_NAME,
      CLOUDINARY_API_KEY,
      CLOUDINARY_API_SECRET,
    } = process.env;

    if (
      !CLOUDINARY_CLOUD_NAME ||
      !CLOUDINARY_API_KEY ||
      !CLOUDINARY_API_SECRET
    ) {
      return res.status(500).json({
        success: false,
        message: "Konfigurasi Cloudinary belum lengkap",
      });
    }

    try {
      const result = await new Promise((resolve, reject) => {
        const stream = cloudinary.uploader.upload_stream(
          {
            folder: `food_images/${req.user.uid}`,
            resource_type: "image",
          },
          (error, result) => {
            if (error) {
              return reject(error);
            }

            resolve(result);
          }
        );

        stream.end(req.file.buffer);
      });

      return res.status(201).json({
        success: true,
        message: "Foto makanan berhasil diunggah",
        data: {
          imageUrl: result.secure_url,
          publicId: result.public_id,
          format: result.format,
          bytes: result.bytes,
        },
      });
    } catch (error) {
      console.error("Cloudinary upload error:", error.message);

      return res.status(500).json({
        success: false,
        message: "Gagal mengunggah foto makanan",
      });
    }
  }
);

module.exports = router;