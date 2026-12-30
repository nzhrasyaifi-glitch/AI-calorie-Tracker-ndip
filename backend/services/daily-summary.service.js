
const { db } = require("../config/firebase");

const usersCollection = db.collection("users");

const ALLOWED_FIELDS = [
  "totalCalories",
  "totalProtein",
  "totalCarbs",
  "totalFat",
];

function validateDate(date) {
  if (typeof date !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
    throw new Error("Tanggal harus menggunakan format YYYY-MM-DD");
  }

  const parsedDate = new Date(`${date}T00:00:00.000Z`);

  if (
    Number.isNaN(parsedDate.getTime()) ||
    parsedDate.toISOString().slice(0, 10) !== date
  ) {
    throw new Error("Tanggal tidak valid");
  }
}

function validateSummaryData(data) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data ringkasan harus berupa object");
  }

  const fields = Object.keys(data);

  if (fields.length === 0) {
    throw new Error("Data ringkasan tidak boleh kosong");
  }

  for (const field of fields) {
    if (!ALLOWED_FIELDS.includes(field)) {
      throw new Error(`Field ${field} tidak diizinkan`);
    }

    if (
      typeof data[field] !== "number" ||
      !Number.isFinite(data[field]) ||
      data[field] < 0
    ) {
      throw new Error(`${field} harus berupa angka minimal 0`);
    }
  }

  for (const field of ALLOWED_FIELDS) {
    if (data[field] === undefined) {
      throw new Error(`Field ${field} wajib diisi`);
    }
  }
}

// Membaca ringkasan harian
async function getDailySummary(uid, date) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  validateDate(date);

  const snapshot = await usersCollection
    .doc(uid)
    .collection("daily_summaries")
    .doc(date)
    .get();

  if (!snapshot.exists) {
    return null;
  }

  return {
    date: snapshot.id,
    ...snapshot.data(),
  };
}

// Membuat atau memperbarui ringkasan harian
async function saveDailySummary(uid, date, summaryData) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  validateDate(date);
  validateSummaryData(summaryData);

  const summaryRef = usersCollection
    .doc(uid)
    .collection("daily_summaries")
    .doc(date);

  const snapshot = await summaryRef.get();
  const now = new Date();

  const summary = {
    date,
    ...summaryData,
    ...(snapshot.exists
      ? { ...snapshot.data(), ...summaryData, date }
      : summaryData),
    updatedAt: now,
  };

  await summaryRef.set(summary);

  return summary;
}

module.exports = {
  getDailySummary,
  saveDailySummary,
};
