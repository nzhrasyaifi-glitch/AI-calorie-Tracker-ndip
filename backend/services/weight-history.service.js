const { db } = require("../config/firebase");

const weightHistoryCollection = (uid) => {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  return db.collection("users").doc(uid).collection("weight_history");
};

// VALIDASI DATA
function validateWeightData(data) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data berat badan tidak valid");
  }

  const allowedFields = ["weightKg", "recordedAt"];
  const invalidFields = Object.keys(data).filter(
    (field) => !allowedFields.includes(field)
  );

  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  if (
    typeof data.weightKg !== "number" ||
    !Number.isFinite(data.weightKg) ||
    data.weightKg <= 0 ||
    data.weightKg > 500
  ) {
    throw new Error("Berat badan harus berupa angka antara 0 dan 500 kg");
  }

  if (
    data.recordedAt !== undefined &&
    !(data.recordedAt instanceof Date) &&
    !(typeof data.recordedAt === "string" && !Number.isNaN(Date.parse(data.recordedAt)))
  ) {
    throw new Error("Waktu pengukuran tidak valid");
  }
}

// MEMBUAT CATATAN BERAT BADAN
async function createWeightHistory(uid, weightData) {
  validateWeightData(weightData);

  const now = new Date();

  const recordedAt = weightData.recordedAt
    ? new Date(weightData.recordedAt)
    : now;

  const docRef = weightHistoryCollection(uid).doc();

  const data = {
    weightKg: weightData.weightKg,
    recordedAt,
    createdAt: now,
  };

  await docRef.set(data);

  return {
    weightId: docRef.id,
    ...data,
  };
}

// MEMBACA RIWAYAT BERAT BADAN
async function getWeightHistory(uid) {
  const snapshot = await weightHistoryCollection(uid)
    .orderBy("recordedAt", "desc")
    .get();

  return snapshot.docs.map((doc) => ({
    weightId: doc.id,
    ...doc.data(),
  }));
}

// MEMPERBARUI CATATAN BERAT BADAN
async function updateWeightHistory(uid, weightId, updates) {
  if (!weightId) {
    throw new Error("Weight ID wajib diisi");
  }

  validateWeightData(updates);

  const allowedFields = ["weightKg", "recordedAt"];
  const fields = Object.keys(updates);

  if (fields.length === 0) {
    throw new Error("Data perubahan tidak boleh kosong");
  }

  const docRef = weightHistoryCollection(uid).doc(weightId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Catatan berat badan tidak ditemukan");
  }

  const data = { ...updates };

  if (data.recordedAt) {
    data.recordedAt = new Date(data.recordedAt);
  }

  await docRef.update(data);

  const updatedSnapshot = await docRef.get();

  return {
    weightId: docRef.id,
    ...updatedSnapshot.data(),
  };
}

// MENGHAPUS CATATAN BERAT BADAN
async function deleteWeightHistory(uid, weightId) {
  if (!weightId) {
    throw new Error("Weight ID wajib diisi");
  }

  const docRef = weightHistoryCollection(uid).doc(weightId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Catatan berat badan tidak ditemukan");
  }

  await docRef.delete();

  return {
    success: true,
    message: "Catatan berat badan berhasil dihapus",
  };
}

module.exports = {
  createWeightHistory,
  getWeightHistory,
  updateWeightHistory,
  deleteWeightHistory,
};