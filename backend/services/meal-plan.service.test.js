const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const { db } = require("../config/firebase");

const {
  createMealPlan,
  getMealPlans,
  updateMealPlan,
  deleteMealPlan,
} = require("./meal-plan.service");

const testUid = "test-meal-plan-user";

before(async () => {
  await db.collection("users").doc(testUid).set({
    name: "Test User",
  });
});

after(async () => {
  const snapshot = await db
    .collection("users")
    .doc(testUid)
    .collection("meal_plans")
    .get();

  for (const doc of snapshot.docs) {
    await doc.ref.delete();
  }

  await db.collection("users").doc(testUid).delete();
});

const sampleMealPlan = {
  date: "2026-12-24",
  meals: [
    {
      mealType: "Sarapan",
      foodName: "Nasi Goreng",
      calories: 400,
    },
    {
      mealType: "Makan Siang",
      foodName: "Ayam dan Nasi",
      calories: 600,
    },
  ],
  totalCalories: 1000,
};

test("Berhasil membuat meal plan", async () => {
  const result = await createMealPlan(testUid, sampleMealPlan);

  assert.equal(result.date, sampleMealPlan.date);
  assert.equal(result.totalCalories, 1000);
  assert.ok(result.mealPlanId);
  assert.ok(result.createdAt);
  assert.ok(result.updatedAt);
});

test("Berhasil membaca meal plan", async () => {
  await createMealPlan(testUid, sampleMealPlan);

  const result = await getMealPlans(testUid);

  assert.ok(result.length > 0);
  assert.equal(result[0].date, "2026-12-24");
});

test("Berhasil memperbarui meal plan", async () => {
  const created = await createMealPlan(testUid, sampleMealPlan);

  const updated = await updateMealPlan(
    testUid,
    created.mealPlanId,
    {
      totalCalories: 1200,
    }
  );

  assert.equal(updated.totalCalories, 1200);
});

test("Berhasil menghapus meal plan", async () => {
  const created = await createMealPlan(testUid, sampleMealPlan);

  const result = await deleteMealPlan(testUid, created.mealPlanId);

  assert.equal(result.success, true);
});

test("Menolak tanggal meal plan yang tidak valid", async () => {
  await assert.rejects(
    createMealPlan(testUid, {
      ...sampleMealPlan,
      date: "2026-02-30",
    }),
    /Tanggal tidak valid/
  );
});

test("Menolak total kalori yang tidak valid", async () => {
  await assert.rejects(
    createMealPlan(testUid, {
      ...sampleMealPlan,
      totalCalories: -100,
    }),
    /Total kalori harus/
  );
});