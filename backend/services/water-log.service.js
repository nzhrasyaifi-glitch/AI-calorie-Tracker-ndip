const { db } = require("../config/firebase");

const waterLogCollection = (uid) => {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  return db.collection("users").doc(uid).collection("water_logs");
};

// VALIDASI DATA
function validateWaterData(data) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data konsumsi air tidak valid");
  }

  const allowedFields = ["amountMl", "recordedAt"];

  const invalidFields = Object.keys(data).filter(
    (field) => !allowedFields.includes(field)
  );

  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  if (
    typeof data.amountMl !== "number" ||
    !Number.isFinite(data.amountMl) ||
    data.amountMl <= 0 ||
    data.amountMl > 10000
  ) {
    throw new Error("Jumlah air harus antara 1 dan 10000 ml");
  }

  if (
    data.recordedAt !== undefined &&
    !(data.recordedAt instanceof Date) &&
    !(typeof data.recordedAt === "string" &&
      !Number.isNaN(Date.parse(data.recordedAt)))
  ) {
    throw new Error("Waktu pencatatan tidak valid");
  }
}

// MEMBUAT CATATAN AIR
async function createWaterLog(uid, waterData) {
  validateWaterData(waterData);

  const now = new Date();
  const recordedAt = waterData.recordedAt
    ? new Date(waterData.recordedAt)
    : now;

  const docRef = waterLogCollection(uid).doc();

  const data = {
    amountMl: waterData.amountMl,
    recordedAt,
    createdAt: now,
  };

  await docRef.set(data);

  return {
    waterLogId: docRef.id,
    ...data,
  };
}

// MEMBACA CATATAN AIR
async function getWaterLogs(uid) {
  const snapshot = await waterLogCollection(uid)
    .orderBy("recordedAt", "desc")
    .get();

  return snapshot.docs.map((doc) => ({
    waterLogId: doc.id,
    ...doc.data(),
  }));
}

// MEMPERBARUI CATATAN AIR
async function updateWaterLog(uid, waterLogId, updates) {
  if (!waterLogId) {
    throw new Error("Water Log ID wajib diisi");
  }

  validateWaterData(updates);

  if (Object.keys(updates).length === 0) {
    throw new Error("Data perubahan tidak boleh kosong");
  }

  const docRef = waterLogCollection(uid).doc(waterLogId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Catatan konsumsi air tidak ditemukan");
  }

  const data = { ...updates };

  if (data.recordedAt) {
    data.recordedAt = new Date(data.recordedAt);
  }

  await docRef.update(data);

  const updatedSnapshot = await docRef.get();

  return {
    waterLogId: docRef.id,
    ...updatedSnapshot.data(),
  };
}

// MENGHAPUS CATATAN AIR
async function deleteWaterLog(uid, waterLogId) {
  if (!waterLogId) {
    throw new Error("Water Log ID wajib diisi");
  }

  const docRef = waterLogCollection(uid).doc(waterLogId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Catatan konsumsi air tidak ditemukan");
  }

  await docRef.delete();

  return {
    success: true,
    message: "Catatan konsumsi air berhasil dihapus",
  };
}

module.exports = {
  createWaterLog,
  getWaterLogs,
  updateWaterLog,
  deleteWaterLog,
};