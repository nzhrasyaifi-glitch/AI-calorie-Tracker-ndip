const { db } = require("../config/firebase");

const aiResultCollection = (uid) => {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  return db.collection("users").doc(uid).collection("ai_results");
};

// VALIDASI DATA AI
function validateAIResult(data) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data hasil AI tidak valid");
  }

  const allowedFields = [
    "imageUrl",
    "foodName",
    "confidence",
    "estimatedCalories",
    "estimatedProtein",
    "estimatedCarbs",
    "estimatedFat",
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

  if (typeof data.imageUrl !== "string" || !data.imageUrl.trim()) {
    throw new Error("Image URL wajib berupa teks");
  }

  if (typeof data.foodName !== "string" || !data.foodName.trim()) {
    throw new Error("Nama makanan wajib diisi");
  }

  if (
    typeof data.confidence !== "number" ||
    !Number.isFinite(data.confidence) ||
    data.confidence < 0 ||
    data.confidence > 1
  ) {
    throw new Error("Confidence harus berupa angka antara 0 dan 1");
  }

  const numericFields = [
    "estimatedCalories",
    "estimatedProtein",
    "estimatedCarbs",
    "estimatedFat",
  ];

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

// MENYIMPAN HASIL AI
async function createAIResult(uid, resultData) {
  validateAIResult(resultData);

  const docRef = aiResultCollection(uid).doc();

  const data = {
    ...resultData,
    createdAt: new Date(),
  };

  await docRef.set(data);

  return {
    resultId: docRef.id,
    ...data,
  };
}

// MEMBACA SELURUH HASIL AI
async function getAIResults(uid) {
  const snapshot = await aiResultCollection(uid)
    .orderBy("createdAt", "desc")
    .get();

  return snapshot.docs.map((doc) => ({
    resultId: doc.id,
    ...doc.data(),
  }));
}

// MEMBACA SATU HASIL AI
async function getAIResultById(uid, resultId) {
  if (!resultId) {
    throw new Error("Result ID wajib diisi");
  }

  const docRef = aiResultCollection(uid).doc(resultId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    return null;
  }

  return {
    resultId: snapshot.id,
    ...snapshot.data(),
  };
}

// MENGHAPUS HASIL AI
async function deleteAIResult(uid, resultId) {
  if (!resultId) {
    throw new Error("Result ID wajib diisi");
  }

  const docRef = aiResultCollection(uid).doc(resultId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Hasil AI tidak ditemukan");
  }

  await docRef.delete();

  return {
    success: true,
    message: "Hasil AI berhasil dihapus",
  };
}

module.exports = {
  createAIResult,
  getAIResults,
  getAIResultById,
  deleteAIResult,
};