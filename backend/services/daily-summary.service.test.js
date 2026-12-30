
const { test, describe, before, after } = require("node:test");
const assert = require("node:assert/strict");

const {
  getDailySummary,
  saveDailySummary,
} = require("./daily-summary.service");

const { db } = require("../config/firebase");

const TEST_UID = "daily_summary_test_user";
const TEST_DATE = "2026-12-24";

const summaryData = {
  totalCalories: 1800,
  totalProtein: 90,
  totalCarbs: 220,
  totalFat: 60,
};

describe("Daily Summary Service", () => {
  before(async () => {
    await db
      .collection("users")
      .doc(TEST_UID)
      .collection("daily_summaries")
      .doc(TEST_DATE)
      .delete();
  });

  after(async () => {
    await db
      .collection("users")
      .doc(TEST_UID)
      .collection("daily_summaries")
      .doc(TEST_DATE)
      .delete();
  });

  test("Berhasil membuat ringkasan harian", async () => {
    const result = await saveDailySummary(
      TEST_UID,
      TEST_DATE,
      summaryData
    );

    assert.equal(result.totalCalories, 1800);
    assert.equal(result.totalProtein, 90);
  });

  test("Berhasil membaca ringkasan harian", async () => {
    const result = await getDailySummary(TEST_UID, TEST_DATE);

    assert.notEqual(result, null);
    assert.equal(result.totalCalories, 1800);
    assert.equal(result.totalCarbs, 220);
  });

  test("Berhasil memperbarui ringkasan harian", async () => {
    const result = await saveDailySummary(
      TEST_UID,
      TEST_DATE,
      {
        totalCalories: 2000,
        totalProtein: 100,
        totalCarbs: 240,
        totalFat: 65,
      }
    );

    assert.equal(result.totalCalories, 2000);
    assert.equal(result.totalProtein, 100);
  });

  test("Menolak data ringkasan tidak valid", async () => {
    await assert.rejects(
      saveDailySummary(TEST_UID, TEST_DATE, {
        totalCalories: -100,
        totalProtein: 90,
        totalCarbs: 220,
        totalFat: 60,
      }),
      /totalCalories harus berupa angka minimal 0/
    );
  });

  test("Menolak tanggal tidak valid", async () => {
    await assert.rejects(
      getDailySummary(TEST_UID, "24-12-2026"),
      /Tanggal harus menggunakan format YYYY-MM-DD/
    );
  });

  test("Menolak data ringkasan yang tidak lengkap", async () => {
    await assert.rejects(
      saveDailySummary(TEST_UID, TEST_DATE, {
        totalCalories: 1800,
        totalProtein: 90,
      }),
      /Field totalCarbs wajib diisi/
    );
  });
});
