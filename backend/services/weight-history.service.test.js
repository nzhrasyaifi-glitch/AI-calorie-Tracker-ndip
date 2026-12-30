const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const { db } = require("../config/firebase");

const {
  createWeightHistory,
  getWeightHistory,
  updateWeightHistory,
  deleteWeightHistory,
} = require("./weight-history.service");

const testUid = "test-weight-history-user";

before(async () => {
  await db.collection("users").doc(testUid).set({
    name: "Test User",
  });
});

after(async () => {
  const snapshot = await db
    .collection("users")
    .doc(testUid)
    .collection("weight_history")
    .get();

  for (const doc of snapshot.docs) {
    await doc.ref.delete();
  }

  await db.collection("users").doc(testUid).delete();
});

test("Berhasil membuat catatan berat badan", async () => {
  const result = await createWeightHistory(testUid, {
    weightKg: 60,
  });

  assert.equal(result.weightKg, 60);
  assert.ok(result.weightId);
  assert.ok(result.recordedAt);
  assert.ok(result.createdAt);
});

test("Berhasil membaca riwayat berat badan", async () => {
  await createWeightHistory(testUid, {
    weightKg: 61,
  });

  const result = await getWeightHistory(testUid);

  assert.ok(result.length > 0);
  assert.equal(typeof result[0].weightKg, "number");
});

test("Berhasil memperbarui catatan berat badan", async () => {
  const created = await createWeightHistory(testUid, {
    weightKg: 62,
  });

  const updated = await updateWeightHistory(testUid, created.weightId, {
    weightKg: 63,
  });

  assert.equal(updated.weightKg, 63);
});

test("Berhasil menghapus catatan berat badan", async () => {
  const created = await createWeightHistory(testUid, {
    weightKg: 64,
  });

  const result = await deleteWeightHistory(testUid, created.weightId);

  assert.equal(result.success, true);
});

test("Menolak berat badan yang tidak valid", async () => {
  await assert.rejects(
    createWeightHistory(testUid, {
      weightKg: -10,
    }),
    /Berat badan harus/
  );
});