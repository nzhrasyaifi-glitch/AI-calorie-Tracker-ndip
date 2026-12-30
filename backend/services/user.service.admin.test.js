
const { describe, it, before, after } = require("node:test");
const assert = require("node:assert/strict");

// Pastikan pengujian hanya menggunakan Firestore Emulator.
process.env.FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080";

const { db } = require("../config/firebase");
const {
  getUserProfile,
  createUserProfile,
  updateUserProfile,
} = require("./user.service");

const TEST_UID = "test-user-profile-service";

describe("User Profile Service", () => {
  before(async () => {
    await db.collection("users").doc(TEST_UID).delete();
  });

  after(async () => {
    await db.collection("users").doc(TEST_UID).delete();
  });

  it("Berhasil membuat profil pengguna", async () => {
    const profile = await createUserProfile(TEST_UID, {
      name: "Pengguna Tes",
      email: "test@example.com",
    });

    assert.equal(profile.uid, TEST_UID);
    assert.equal(profile.name, "Pengguna Tes");
    assert.ok(profile.createdAt);
    assert.ok(profile.updatedAt);
  });

  it("Berhasil membaca profil pengguna", async () => {
    const profile = await getUserProfile(TEST_UID);

    assert.equal(profile.uid, TEST_UID);
    assert.equal(profile.name, "Pengguna Tes");
  });

  it("Berhasil memperbarui profil pengguna", async () => {
    const profile = await updateUserProfile(TEST_UID, {
      name: "Nama Baru",
    });

    assert.equal(profile.name, "Nama Baru");
  });

  it("Menolak pembuatan profil duplikat", async () => {
    await assert.rejects(
      createUserProfile(TEST_UID, {
        name: "Duplikat",
      }),
      /Profil pengguna sudah tersedia/
    );
  });

  it("Mengembalikan null jika profil tidak ditemukan", async () => {
    const profile = await getUserProfile("user-tidak-ada");

    assert.equal(profile, null);
  });
});
