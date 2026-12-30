const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const { db } = require("../config/firebase");

const {
  createWaterLog,
  getWaterLogs,
  updateWaterLog,
  deleteWaterLog,
} = require("./water-log.service");

const testUid = "test-water-log-user";

before(async () => {
  await db.collection("users").doc(testUid).set({
    name: "Test User",
  });
});

after(async () => {
  const snapshot = await db
    .collection("users")
    .doc(testUid)
    .collection("water_logs")
    .get();

  for (const doc of snapshot.docs) {
    await doc.ref.delete();
  }

  await db.collection("users").doc(testUid).delete();
});

test("Berhasil membuat catatan konsumsi air", async () => {
  const result = await createWaterLog(testUid, {
    amountMl: 250,
  });

  assert.equal(result.amountMl, 250);
  assert.ok(result.waterLogId);
  assert.ok(result.recordedAt);
  assert.ok(result.createdAt);
});

test("Berhasil membaca catatan konsumsi air", async () => {
  await createWaterLog(testUid, {
    amountMl: 500,
  });

  const result = await getWaterLogs(testUid);

  assert.ok(result.length > 0);
  assert.equal(typeof result[0].amountMl, "number");
});

test("Berhasil memperbarui catatan konsumsi air", async () => {
  const created = await createWaterLog(testUid, {
    amountMl: 300,
  });

  const updated = await updateWaterLog(testUid, created.waterLogId, {
    amountMl: 400,
  });

  assert.equal(updated.amountMl, 400);
});

test("Berhasil menghapus catatan konsumsi air", async () => {
  const created = await createWaterLog(testUid, {
    amountMl: 350,
  });

  const result = await deleteWaterLog(testUid, created.waterLogId);

  assert.equal(result.success, true);
});

test("Menolak jumlah konsumsi air yang tidak valid", async () => {
  await assert.rejects(
    createWaterLog(testUid, {
      amountMl: -100,
    }),
    /Jumlah air harus/
  );
});