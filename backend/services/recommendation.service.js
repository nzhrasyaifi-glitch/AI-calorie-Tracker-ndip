const { db } = require("../config/firebase");

const recommendationCollection = (uid) => {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  return db.collection("users").doc(uid).collection("recommendations");
};

// VALIDASI DATA REKOMENDASI
function validateRecommendation(data) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data rekomendasi tidak valid");
  }

  const allowedFields = [
    "foodName",
    "description",
    "calories",
    "protein",
    "carbs",
    "fat",
    "reason",
  ];

  const invalidFields = Object.keys(data).filter(
    (field) => !allowedFields.includes(field)
  );

  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  for (const field of allowedFields) {
    if (data[field] === undefined) {
      throw new Error(`Field ${field} wajib diisi`);
    }
  }

  const textFields = ["foodName", "description", "reason"];

  for (const field of textFields) {
    if (typeof data[field] !== "string" || !data[field].trim()) {
      throw new Error(`${field} wajib berupa teks dan tidak boleh kosong`);
    }
  }

  const numericFields = ["calories", "protein", "carbs", "fat"];

  for (const field of numericFields) {
    if (
      typeof data[field] !== "number" ||
      !Number.isFinite(data[field]) ||
      data[field] < 0
    ) {
      throw new Error(`${field} harus berupa angka minimal 0`);
    }
  }
}

// MEMBUAT REKOMENDASI
async function createRecommendation(uid, recommendationData) {
  validateRecommendation(recommendationData);

  const docRef = recommendationCollection(uid).doc();

  const data = {
    ...recommendationData,
    createdAt: new Date(),
  };

  await docRef.set(data);

  return {
    recommendationId: docRef.id,
    ...data,
  };
}

// MEMBACA SELURUH REKOMENDASI
async function getRecommendations(uid) {
  const snapshot = await recommendationCollection(uid)
    .orderBy("createdAt", "desc")
    .get();

  return snapshot.docs.map((doc) => ({
    recommendationId: doc.id,
    ...doc.data(),
  }));
}

// MEMBACA REKOMENDASI BERDASARKAN ID
async function getRecommendationById(uid, recommendationId) {
  if (!recommendationId) {
    throw new Error("Recommendation ID wajib diisi");
  }

  const docRef = recommendationCollection(uid).doc(recommendationId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    return null;
  }

  return {
    recommendationId: snapshot.id,
    ...snapshot.data(),
  };
}

// MENGHAPUS REKOMENDASI
async function deleteRecommendation(uid, recommendationId) {
  if (!recommendationId) {
    throw new Error("Recommendation ID wajib diisi");
  }

  const docRef = recommendationCollection(uid).doc(recommendationId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Rekomendasi tidak ditemukan");
  }

  await docRef.delete();

  return {
    success: true,
    message: "Rekomendasi berhasil dihapus",
  };
}

module.exports = {
  createRecommendation,
  getRecommendations,
  getRecommendationById,
  deleteRecommendation,
};