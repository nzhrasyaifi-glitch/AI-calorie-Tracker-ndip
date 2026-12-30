
const { describe, it, before, after } = require("node:test");
const assert = require("node:assert/strict");

process.env.FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080";

const { db } = require("../config/firebase");

const {
  createFoodLog,
  getFoodLogs,
  updateFoodLog,
  deleteFoodLog,
} = require("./food-log.service");

const TEST_UID = "test-food-log-service";

let testLogId;

describe("Food Log Service", () => {
  before(async () => {
    const logs = await db
      .collection("users")
      .doc(TEST_UID)
      .collection("food_logs")
      .get();

    for (const doc of logs.docs) {
      await doc.ref.delete();
    }
  });

  after(async () => {
    const logs = await db
      .collection("users")
      .doc(TEST_UID)
      .collection("food_logs")
      .get();

    for (const doc of logs.docs) {
      await doc.ref.delete();
    }
  });

  it("Berhasil membuat catatan makanan manual", async () => {
    const result = await createFoodLog(TEST_UID, {
      foodId: null,
      foodName: "Nasi Goreng",
      quantity: 1,
      servingSize: 250,
      calories: 300,
      protein: 8,
      carbs: 45,
      fat: 10,
      mealType: "Makan Siang",
      inputMethod: "manual",
      consumedAt: new Date(),
      localDate: "2026-12-24",
      timezoneId: "Asia/Jakarta",
    });

    testLogId = result.logId;

    assert.ok(testLogId);
    assert.equal(result.foodName, "Nasi Goreng");
  });

  it("Berhasil membaca catatan makanan", async () => {
    const logs = await getFoodLogs(TEST_UID);

    assert.equal(logs.length, 1);
    assert.equal(logs[0].foodName, "Nasi Goreng");
  });

  it("Berhasil memperbarui catatan makanan", async () => {
    const result = await updateFoodLog(
      TEST_UID,
      testLogId,
      { foodName: "Nasi Goreng Spesial" }
    );

    assert.equal(result.foodName, "Nasi Goreng Spesial");
  });

  it("Berhasil menghapus catatan makanan", async () => {
    const result = await deleteFoodLog(TEST_UID, testLogId);

    assert.equal(result.success, true);

    const logs = await getFoodLogs(TEST_UID);
    assert.equal(logs.length, 0);
  });

  it("Menolak pembuatan catatan dengan metode AI", async () => {
    await assert.rejects(
      createFoodLog(TEST_UID, {
        foodId: null,
        foodName: "Mie Goreng",
        quantity: 1,
        servingSize: 250,
        calories: 300,
        protein: 8,
        carbs: 45,
        fat: 10,
        mealType: "Makan Siang",
        inputMethod: "ai",
        consumedAt: new Date(),
        localDate: "2026-12-24",
        timezoneId: "Asia/Jakarta",
      }),
      /Food Log hanya boleh dibuat secara manual/
    );
  });
});
