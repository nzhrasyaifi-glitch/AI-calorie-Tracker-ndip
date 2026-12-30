
const { db } = require("../config/firebase");

const usersCollection = db.collection("users");

const allowedMealTypes = [
  "Sarapan",
  "Makan Siang",
  "Makan Malam",
  "Camilan",
];

const allowedFields = [
  "foodId",
  "foodName",
  "quantity",
  "servingSize",
  "calories",
  "protein",
  "carbs",
  "fat",
  "mealType",
  "inputMethod",
  "consumedAt",
  "localDate",
  "timezoneId",
];

function validateFoodLog(data) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data makanan tidak valid");
  }

  const invalidFields = Object.keys(data).filter(
    (field) => !allowedFields.includes(field)
  );

  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  for (const field of allowedFields) {
    if (!(field in data)) {
      throw new Error(`Field ${field} wajib diisi`);
    }
  }

  if (data.foodId !== null && typeof data.foodId !== "string") {
    throw new Error("foodId harus berupa string atau null");
  }

  if (typeof data.foodName !== "string" || !data.foodName.trim()) {
    throw new Error("Nama makanan wajib diisi");
  }

  const numericLimits = {
    quantity: 1000,
    servingSize: 10000,
    calories: 1000000,
    protein: 1000000,
    carbs: 1000000,
    fat: 1000000,
  };

  for (const [field, max] of Object.entries(numericLimits)) {
    const value = data[field];

    if (
      typeof value !== "number" ||
      !Number.isFinite(value) ||
      value < 0 ||
      value > max ||
      (["quantity", "servingSize"].includes(field) && value === 0)
    ) {
      throw new Error(`Nilai ${field} tidak valid`);
    }
  }

  if (!allowedMealTypes.includes(data.mealType)) {
    throw new Error("Jenis makanan tidak valid");
  }

  if (!["manual", "ai"].includes(data.inputMethod)) {
    throw new Error("Metode input tidak valid");
  }

  const validDate =
    data.consumedAt instanceof Date ||
    (data.consumedAt &&
      typeof data.consumedAt.toDate === "function");

  if (!validDate) {
    throw new Error("consumedAt harus berupa Timestamp atau Date");
  }

  if (
    typeof data.localDate !== "string" ||
    !/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/.test(data.localDate)
  ) {
    throw new Error("Format localDate tidak valid");
  }

  if (
    typeof data.timezoneId !== "string" ||
    !/^(UTC|GMT|[A-Za-z_+-]+(\/[A-Za-z0-9_+.-]+)+)$/.test(
      data.timezoneId
    )
  ) {
    throw new Error("Format timezoneId tidak valid");
  }
}

// MEMBUAT CATATAN MAKANAN MANUAL
async function createFoodLog(uid, foodData) {
  if (!uid) throw new Error("UID pengguna wajib diisi");

  validateFoodLog(foodData);

  if (foodData.inputMethod !== "manual") {
    throw new Error("Food Log hanya boleh dibuat secara manual oleh pengguna");
  }

  const now = new Date();

  const data = {
    ...foodData,
    createdAt: now,
    updatedAt: now,
  };

  const foodLogRef = usersCollection
    .doc(uid)
    .collection("food_logs")
    .doc();

  await foodLogRef.set(data);

  return {
    logId: foodLogRef.id,
    ...data,
  };
}

// MEMBACA CATATAN MAKANAN
async function getFoodLogs(uid) {
  if (!uid) throw new Error("UID pengguna wajib diisi");

  const snapshot = await usersCollection
    .doc(uid)
    .collection("food_logs")
    .orderBy("consumedAt", "desc")
    .get();

  return snapshot.docs.map((doc) => ({
    logId: doc.id,
    ...doc.data(),
  }));
}

// MEMPERBARUI CATATAN MAKANAN
async function updateFoodLog(uid, logId, updates) {
  if (!uid || !logId) {
    throw new Error("UID dan ID catatan wajib diisi");
  }

  if (
    !updates ||
    typeof updates !== "object" ||
    Array.isArray(updates)
  ) {
    throw new Error("Data perubahan tidak valid");
  }

  const fields = Object.keys(updates);

  if (fields.length === 0) {
    throw new Error("Tidak ada data yang diperbarui");
  }

  const invalidFields = fields.filter(
    (field) => !allowedFields.includes(field) || field === "inputMethod"
  );

  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  const foodLogRef = usersCollection
    .doc(uid)
    .collection("food_logs")
    .doc(logId);

  const snapshot = await foodLogRef.get();

  if (!snapshot.exists) {
    throw new Error("Catatan makanan tidak ditemukan");
  }

  const existingData = snapshot.data();

  if (existingData.inputMethod !== "manual") {
    throw new Error("Catatan makanan AI tidak boleh diperbarui melalui Food Log");
  }

  const mergedData = {
    ...existingData,
    ...updates,
  };

  // Validasi hanya field makanan, bukan timestamp sistem.
  const foodData = {};

  for (const field of allowedFields) {
    foodData[field] = mergedData[field];
  }

  validateFoodLog(foodData);

  await foodLogRef.update({
    ...updates,
    updatedAt: new Date(),
  });

  const updatedSnapshot = await foodLogRef.get();

  return {
    logId,
    ...updatedSnapshot.data(),
  };
}

// MENGHAPUS CATATAN MAKANAN
async function deleteFoodLog(uid, logId) {
  if (!uid || !logId) {
    throw new Error("UID dan ID catatan wajib diisi");
  }

  const foodLogRef = usersCollection
    .doc(uid)
    .collection("food_logs")
    .doc(logId);

  const snapshot = await foodLogRef.get();

  if (!snapshot.exists) {
    throw new Error("Catatan makanan tidak ditemukan");
  }

  await foodLogRef.delete();

  return {
    success: true,
    message: "Catatan makanan berhasil dihapus",
  };
}

module.exports = {
  createFoodLog,
  getFoodLogs,
  updateFoodLog,
  deleteFoodLog,
};
