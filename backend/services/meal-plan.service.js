const { db } = require("../config/firebase");

const mealPlanCollection = (uid) => {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  return db.collection("users").doc(uid).collection("meal_plans");
};

// VALIDASI TANGGAL
function validateDate(date) {
  if (
    typeof date !== "string" ||
    !/^\d{4}-\d{2}-\d{2}$/.test(date)
  ) {
    throw new Error("Format tanggal harus YYYY-MM-DD");
  }

  const parsed = new Date(`${date}T00:00:00.000Z`);

  if (
    Number.isNaN(parsed.getTime()) ||
    parsed.toISOString().slice(0, 10) !== date
  ) {
    throw new Error("Tanggal tidak valid");
  }
}

// VALIDASI DATA MEAL PLAN
function validateMealPlanData(data, isUpdate = false) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data meal plan tidak valid");
  }

  const allowedFields = ["date", "meals", "totalCalories"];

  const invalidFields = Object.keys(data).filter(
    (field) => !allowedFields.includes(field)
  );

  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  if (Object.keys(data).length === 0) {
    throw new Error("Data meal plan tidak boleh kosong");
  }

  if (!isUpdate || data.date !== undefined) {
    if (data.date === undefined) {
      throw new Error("Tanggal meal plan wajib diisi");
    }

    validateDate(data.date);
  }

  if (!isUpdate || data.meals !== undefined) {
    if (
      !Array.isArray(data.meals) ||
      data.meals.some(
        (meal) =>
          !meal ||
          typeof meal !== "object" ||
          Array.isArray(meal)
      )
    ) {
      throw new Error("Meals harus berupa array berisi objek makanan");
    }
  }

  if (!isUpdate || data.totalCalories !== undefined) {
    if (
      typeof data.totalCalories !== "number" ||
      !Number.isFinite(data.totalCalories) ||
      data.totalCalories < 0
    ) {
      throw new Error("Total kalori harus berupa angka minimal 0");
    }
  }
}

// MEMBUAT MEAL PLAN
async function createMealPlan(uid, mealPlanData) {
  validateMealPlanData(mealPlanData);

  const now = new Date();
  const docRef = mealPlanCollection(uid).doc();

  const data = {
    date: mealPlanData.date,
    meals: mealPlanData.meals,
    totalCalories: mealPlanData.totalCalories,
    createdAt: now,
    updatedAt: now,
  };

  await docRef.set(data);

  return {
    mealPlanId: docRef.id,
    ...data,
  };
}

// MEMBACA MEAL PLAN
async function getMealPlans(uid) {
  const snapshot = await mealPlanCollection(uid)
    .orderBy("date", "desc")
    .get();

  return snapshot.docs.map((doc) => ({
    mealPlanId: doc.id,
    ...doc.data(),
  }));
}

// MEMPERBARUI MEAL PLAN
async function updateMealPlan(uid, mealPlanId, updates) {
  if (!mealPlanId) {
    throw new Error("Meal Plan ID wajib diisi");
  }

  validateMealPlanData(updates, true);

  const docRef = mealPlanCollection(uid).doc(mealPlanId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Meal plan tidak ditemukan");
  }

  const data = {
    ...updates,
    updatedAt: new Date(),
  };

  await docRef.update(data);

  const updatedSnapshot = await docRef.get();

  return {
    mealPlanId: docRef.id,
    ...updatedSnapshot.data(),
  };
}

// MENGHAPUS MEAL PLAN
async function deleteMealPlan(uid, mealPlanId) {
  if (!mealPlanId) {
    throw new Error("Meal Plan ID wajib diisi");
  }

  const docRef = mealPlanCollection(uid).doc(mealPlanId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Meal plan tidak ditemukan");
  }

  await docRef.delete();

  return {
    success: true,
    message: "Meal plan berhasil dihapus",
  };
}

module.exports = {
  createMealPlan,
  getMealPlans,
  updateMealPlan,
  deleteMealPlan,
};