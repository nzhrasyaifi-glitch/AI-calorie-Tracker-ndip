const { db } = require("../config/firebase");

const usersCollection = db.collection("users");

// MEMBACA PROFIL
async function getUserProfile(uid) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  const snapshot = await usersCollection.doc(uid).get();

  if (!snapshot.exists) {
    return null;
  }

  return {
    uid: snapshot.id,
    ...snapshot.data(),
  };
}

// MEMBUAT PROFIL
async function createUserProfile(uid, profileData) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  if (
    !profileData ||
    typeof profileData !== "object" ||
    Array.isArray(profileData)
  ) {
    throw new Error("Data profil tidak valid");
  }

  const allowedFields = [
    "name",
    "email",
    "dateOfBirth",
    "age",
    "gender",
    "heightCm",
    "weightKg",
    "activityLevel",
    "goal",
    "targetWeightKg",
    "dailyWaterTargetMl",
  ];

  const fields = Object.keys(profileData);

  if (fields.length === 0) {
    throw new Error("Data profil tidak boleh kosong");
  }

  const invalidFields = fields.filter(
    (field) => !allowedFields.includes(field)
  );

  if (invalidFields.length > 0) {
    throw new Error(
      `Field tidak diizinkan: ${invalidFields.join(", ")}`
    );
  }

  const userRef = usersCollection.doc(uid);
  const existingUser = await userRef.get();

  if (existingUser.exists) {
    throw new Error("Profil pengguna sudah tersedia");
  }

  const now = new Date();

  const data = {
    ...profileData,
    uid,
    createdAt: now,
    updatedAt: now,
  };

  await userRef.set(data);

  return data;
}

// MEMPERBARUI PROFIL
async function updateUserProfile(uid, updates) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  if (
    !updates ||
    typeof updates !== "object" ||
    Array.isArray(updates)
  ) {
    throw new Error("Data perubahan tidak valid");
  }

  const allowedFields = [
    "name",
    "dateOfBirth",
    "age",
    "gender",
    "heightCm",
    "weightKg",
    "activityLevel",
    "goal",
    "targetWeightKg",
    "dailyWaterTargetMl",
  ];

  const fields = Object.keys(updates);

  if (fields.length === 0) {
    throw new Error("Tidak ada data yang diperbarui");
  }

  const invalidFields = fields.filter(
    (field) => !allowedFields.includes(field)
  );

  if (invalidFields.length > 0) {
    throw new Error(
      `Field tidak diizinkan: ${invalidFields.join(", ")}`
    );
  }

  const userRef = usersCollection.doc(uid);
  const snapshot = await userRef.get();

  if (!snapshot.exists) {
    throw new Error("Profil pengguna tidak ditemukan");
  }

  await userRef.update({
    ...updates,
    updatedAt: new Date(),
  });

  return getUserProfile(uid);
}

// WAJIB ADA: EXPORT FUNGSI
module.exports = {
  getUserProfile,
  createUserProfile,
  updateUserProfile,
};