const { describe, it, before, after } = require("node:test");
const assert = require("node:assert/strict");

const {
  initializeTestEnvironment,
} = require("@firebase/rules-unit-testing");

const { readFileSync } = require("node:fs");

const PROJECT_ID = "ai-calorie-tracker-5178b";
let testEnv;

describe("User Profile Service", () => {
  before(async () => {
    testEnv = await initializeTestEnvironment({
      projectId: PROJECT_ID,
      firestore: {
        rules: readFileSync("firestore.rules", "utf8"),
      },
    });
  });

  after(async () => {
    if (testEnv) await testEnv.cleanup();
  });

  it("Firebase Emulator dapat membuat konteks pengguna", async () => {
    const context = testEnv.authenticatedContext("test-user-001");
    assert.ok(context.firestore());
  });

  it("Pengguna dapat membaca profil miliknya sendiri", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().doc("users/test-user-001").set({
        uid: "test-user-001",
        name: "Pengguna Tes",
        email: "test@example.com",
      });
    });

    const context = testEnv.authenticatedContext("test-user-001");
    const snapshot = await context.firestore()
      .doc("users/test-user-001")
      .get();

    assert.equal(snapshot.exists(), true);
    assert.equal(snapshot.data().name, "Pengguna Tes");
  });
});