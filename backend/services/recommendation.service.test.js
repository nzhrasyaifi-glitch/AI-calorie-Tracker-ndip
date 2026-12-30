const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const { db } = require("../config/firebase");

const {
  createRecommendation,
  getRecommendations,
  getRecommendationById,
  deleteRecommendation,
} = require("./recommendation.service");

const testUid = "test-recommendation-user";

const sampleRecommendation = {
  foodName: "Salad Ayam",
  description: "Salad dengan dada ayam panggang dan sayuran.",
  calories: 350,
  protein: 30,
  carbs: 25,
  fat: 12,
  reason: "Pilihan makanan tinggi protein.",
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
    .collection("recommendations")
    .get();

  for (const doc of snapshot.docs) {
    await doc.ref.delete();
  }

  await db.collection("users").doc(testUid).delete();
});

test("Berhasil membuat rekomendasi makanan", async () => {
  const result = await createRecommendation(
    testUid,
    sampleRecommendation
  );

  assert.equal(result.foodName, "Salad Ayam");
  assert.equal(result.calories, 350);
  assert.ok(result.recommendationId);
  assert.ok(result.createdAt);
});

test("Berhasil membaca seluruh rekomendasi", async () => {
  await createRecommendation(testUid, sampleRecommendation);

  const results = await getRecommendations(testUid);

  assert.ok(results.length > 0);
  assert.equal(results[0].foodName, "Salad Ayam");
});

test("Berhasil membaca rekomendasi berdasarkan ID", async () => {
  const created = await createRecommendation(
    testUid,
    sampleRecommendation
  );

  const result = await getRecommendationById(
    testUid,
    created.recommendationId
  );

  assert.equal(result.recommendationId, created.recommendationId);
  assert.equal(result.foodName, "Salad Ayam");
});

test("Berhasil menghapus rekomendasi", async () => {
  const created = await createRecommendation(
    testUid,
    sampleRecommendation
  );

  const result = await deleteRecommendation(
    testUid,
    created.recommendationId
  );

  assert.equal(result.success, true);
});

test("Menolak data rekomendasi yang tidak lengkap", async () => {
  await assert.rejects(
    createRecommendation(testUid, {
      foodName: "Salad Ayam",
    }),
    /wajib diisi/
  );
});

test("Menolak kalori negatif", async () => {
  await assert.rejects(
    createRecommendation(testUid, {
      ...sampleRecommendation,
      calories: -100,
    }),
    /calories harus/
  );
});