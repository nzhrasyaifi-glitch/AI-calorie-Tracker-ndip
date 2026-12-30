
const { test, describe, before, after } = require("node:test");
const assert = require("node:assert/strict");

const {
  createDailyTarget,
  getDailyTarget,
  updateDailyTarget,
} = require("./daily-target.service");

const { db } = require("../config/firebase");

const TEST_UID = "daily_target_test_user";
const TEST_DATE = "2026-12-24";

const targetData = {
  calorieTarget: 2000,
  proteinTarget: 100,
  carbsTarget: 250,
  fatTarget: 65,
};

describe("Daily Target Service", () => {
  before(async () => {
    await db
      .collection("users")
      .doc(TEST_UID)
      .collection("daily_targets")
      .doc(TEST_DATE)
      .delete();
  });

  after(async () => {
    await db
      .collection("users")
      .doc(TEST_UID)
      .collection("daily_targets")
      .doc(TEST_DATE)
      .delete();
  });

  test("Berhasil membuat target harian", async () => {
    const result = await createDailyTarget(
      TEST_UID,
      TEST_DATE,
      targetData
    );

    assert.equal(result.calorieTarget, 2000);
    assert.equal(result.proteinTarget, 100);
  });

  test("Berhasil membaca target harian", async () => {
    const result = await getDailyTarget(TEST_UID, TEST_DATE);

    assert.notEqual(result, null);
    assert.equal(result.calorieTarget, 2000);
    assert.equal(result.carbsTarget, 250);
  });

  test("Berhasil memperbarui target harian", async () => {
    const result = await updateDailyTarget(
      TEST_UID,
      TEST_DATE,
      { calorieTarget: 2200 }
    );

    assert.equal(result.calorieTarget, 2200);
  });

  test("Menolak target dengan data tidak valid", async () => {
    await assert.rejects(
      createDailyTarget(TEST_UID, "2026-12-25", {
        calorieTarget: -100,
        proteinTarget: 100,
        carbsTarget: 250,
        fatTarget: 65,
      }),
      /calorieTarget harus berupa angka lebih dari 0/
    );
  });

  test("Menolak tanggal yang tidak valid", async () => {
    await assert.rejects(
      getDailyTarget(TEST_UID, "24-12-2026"),
      /Tanggal harus menggunakan format YYYY-MM-DD/
    );
  });

  test("Menolak pembuatan target duplikat", async () => {
    await assert.rejects(
      createDailyTarget(TEST_UID, TEST_DATE, targetData),
      /Target harian untuk tanggal tersebut sudah ada/
    );
  });
});
