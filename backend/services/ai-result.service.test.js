const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const { db } = require("../config/firebase");

const {
  createAIResult,
  getAIResults,
  getAIResultById,
  deleteAIResult,
} = require("./ai-result.service");

const testUid = "test-ai-result-user";

const sampleAIResult = {
  imageUrl: "https://example.com/test-food.jpg",
  foodName: "Nasi Goreng",
  confidence: 0.95,
  estimatedCalories: 400,
  estimatedProtein: 12,
  estimatedCarbs: 55,
  estimatedFat: 15,
};

before(async () => {
  await db.collection("users").doc(testUid).set({
    name: "Test User",
  });
});

after(async () => {
  const snapshot = await db
    .collection("users")
    .doc(testUid)
    .collection("ai_results")
    .get();

  for (const doc of snapshot.docs) {
    await doc.ref.delete();
  }

  await db.collection("users").doc(testUid).delete();
});

test("Berhasil menyimpan hasil AI", async () => {
  const result = await createAIResult(testUid, sampleAIResult);

  assert.equal(result.foodName, "Nasi Goreng");
  assert.equal(result.estimatedCalories, 400);
  assert.ok(result.resultId);
  assert.ok(result.createdAt);
});

test("Berhasil membaca seluruh hasil AI", async () => {
  await createAIResult(testUid, sampleAIResult);

  const results = await getAIResults(testUid);

  assert.ok(results.length > 0);
  assert.equal(results[0].foodName, "Nasi Goreng");
});

test("Berhasil membaca hasil AI berdasarkan ID", async () => {
  const created = await createAIResult(testUid, sampleAIResult);

  const result = await getAIResultById(testUid, created.resultId);

  assert.equal(result.resultId, created.resultId);
  assert.equal(result.foodName, "Nasi Goreng");
});

test("Berhasil menghapus hasil AI", async () => {
  const created = await createAIResult(testUid, sampleAIResult);

  const result = await deleteAIResult(testUid, created.resultId);

  assert.equal(result.success, true);
});

test("Menolak confidence yang tidak valid", async () => {
  await assert.rejects(
    createAIResult(testUid, {
      ...sampleAIResult,
      confidence: 1.5,
    }),
    /Confidence harus/
  );
});

test("Menolak kalori negatif", async () => {
  await assert.rejects(
    createAIResult(testUid, {
      ...sampleAIResult,
      estimatedCalories: -100,
    }),
    /estimatedCalories harus/
  );
});