
const { db } = require("../config/firebase");

const usersCollection = db.collection("users");

const ALLOWED_FIELDS = [
  "calorieTarget",
  "proteinTarget",
  "carbsTarget",
  "fatTarget",
];

// Validasi format tanggal YYYY-MM-DD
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

// Validasi data target
function validateTargetData(data, requireAll = true) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data target harus berupa object");
  }

  const fields = Object.keys(data);

  if (fields.length === 0) {
    throw new Error("Data target tidak boleh kosong");
  }

  for (const field of fields) {
    if (!ALLOWED_FIELDS.includes(field)) {
      throw new Error(`Field ${field} tidak diizinkan`);
    }

    if (
      typeof data[field] !== "number" ||
      !Number.isFinite(data[field]) ||
      data[field] <= 0
    ) {
      throw new Error(`${field} harus berupa angka lebih dari 0`);
    }
  }

  if (requireAll) {
    for (const field of ALLOWED_FIELDS) {
      if (data[field] === undefined) {
        throw new Error(`Field ${field} wajib diisi`);
      }
    }
  }
}

// Membaca target harian
async function getDailyTarget(uid, date) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  validateDate(date);

  const snapshot = await usersCollection
    .doc(uid)
    .collection("daily_targets")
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

// Membuat target harian
async function createDailyTarget(uid, date, targetData) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  validateDate(date);
  validateTargetData(targetData);

  const targetRef = usersCollection
    .doc(uid)
    .collection("daily_targets")
    .doc(date);

  const snapshot = await targetRef.get();

  if (snapshot.exists) {
    throw new Error("Target harian untuk tanggal tersebut sudah ada");
  }

  const now = new Date();

  const newTarget = {
    date,
    ...targetData,
    createdAt: now,
    updatedAt: now,
  };

  await targetRef.set(newTarget);

  return newTarget;
}

// Memperbarui target harian
async function updateDailyTarget(uid, date, updates) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  validateDate(date);
  validateTargetData(updates, false);

  const targetRef = usersCollection
    .doc(uid)
    .collection("daily_targets")
    .doc(date);

  const snapshot = await targetRef.get();

  if (!snapshot.exists) {
    throw new Error("Target harian tidak ditemukan");
  }

  const updatedData = {
    ...updates,
    updatedAt: new Date(),
  };

  await targetRef.update(updatedData);

  return {
    date,
    ...snapshot.data(),
    ...updatedData,
  };
}

module.exports = {
  getDailyTarget,
  createDailyTarget,
  updateDailyTarget,
};
