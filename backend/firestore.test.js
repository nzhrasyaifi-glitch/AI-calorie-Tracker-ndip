
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails
} = require("@firebase/rules-unit-testing");

const {
  doc,
  getDoc,
  setDoc,
  updateDoc,
  deleteDoc,
  Timestamp,
  serverTimestamp
} = require("firebase/firestore");

const fs = require("node:fs");
const { before, after, test } = require("node:test");

let testEnv;

const TODAY = "2026-12-22";
const NOW = Timestamp.now();

function db(uid = "userA") {
  const email = uid === "userA" ? "usera@example.com" : "userb@example.com";
  return testEnv.authenticatedContext(uid, { email }).firestore();
}

function foodLog() {
  return {
    foodId: "food001",
    foodName: "Nasi Putih",
    quantity: 1,
    servingSize: 100,
    calories: 130,
    protein: 2.7,
    carbs: 28,
    fat: 0.3,
    mealType: "Sarapan",
    inputMethod: "manual",
    consumedAt: NOW,
    localDate: TODAY,
    timezoneId: "Asia/Jakarta",
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp()
  };
}

function weightData() {
  return {
    weight: 60,
    recordedAt: NOW,
    localDate: TODAY,
    timezoneId: "Asia/Jakarta",
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp()
  };
}

function waterData() {
  return {
    amountMl: 250,
    consumedAt: NOW,
    localDate: TODAY,
    timezoneId: "Asia/Jakarta",
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp()
  };
}

function mealPlanData() {
  return {
    foodId: "food001",
    foodName: "Nasi Putih",
    mealType: "Sarapan",
    quantity: 1,
    servingSize: 100,
    calories: 130,
    protein: 2.7,
    carbs: 28,
    fat: 0.3,
    plannedDate: NOW,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp()
  };
}

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: "ai-calorie-tracker-5178b",
    firestore: {
      host: "127.0.0.1",
      port: 8080,
      rules: fs.readFileSync("firestore.rules", "utf8")
    }
  });

  await testEnv.clearFirestore();

  await testEnv.withSecurityRulesDisabled(async (context) => {
    const database = context.firestore();

    await setDoc(doc(database, "users/userA"), {
      uid: "userA",
      name: "User A",
      email: "usera@example.com",
      dateOfBirth: Timestamp.fromDate(new Date("2000-01-01T00:00:00Z")),
      age: 26,
      gender: "Laki-laki",
      heightCm: 170,
      weightKg: 60,
      activityLevel: "moderate",
      goal: "maintain",
      targetWeightKg: 60,
      dailyWaterTargetMl: 2000,
      createdAt: NOW,
      updatedAt: NOW
    });

    await setDoc(doc(database, "users/userB"), {
      uid: "userB",
      name: "User B",
      email: "userb@example.com",
      dateOfBirth: Timestamp.fromDate(new Date("2000-01-01T00:00:00Z")),
      age: 26,
      gender: "Perempuan",
      heightCm: 160,
      weightKg: 55,
      activityLevel: "light",
      goal: "maintain",
      targetWeightKg: 55,
      dailyWaterTargetMl: 2000,
      createdAt: NOW,
      updatedAt: NOW
    });

    await setDoc(doc(database, "food_items/food001"), {
      name: "Nasi Putih",
      category: "Karbohidrat",
      source: "TKPI",
      calories: 130,
      protein: 2.7,
      carbs: 28,
      fat: 0.3,
      servingSize: 100
    });

    const collections = [
      ["food_logs", "log001", foodLog()],
      ["weight_history", "weight001", weightData()],
      ["water_logs", "water001", waterData()],
      ["meal_plans", "plan001", mealPlanData()],
      ["ai_results", "ai001", {
        imageUrl: "https://example.com/food.jpg",
        predictedFood: "Nasi Putih",
        correctedFood: null,
        finalFood: "Nasi Putih",
        confidence: 0.95,
        servingSize: 100,
        calories: 130,
        protein: 2.7,
        carbs: 28,
        fat: 0.3,
        status: "success",
        foodLogId: null,
        createdAt: NOW
      }],
      ["daily_targets", TODAY, {
        date: TODAY,
        calorieTarget: 2000,
        proteinTarget: 100,
        carbsTarget: 275,
        fatTarget: 55,
        createdAt: NOW,
        updatedAt: NOW
      }],
      ["daily_summaries", TODAY, {
        date: TODAY,
        totalCalories: 130,
        totalProtein: 2.7,
        totalCarbs: 28,
        totalFat: 0.3,
        calorieTarget: 2000,
        remainingCalories: 1870,
        updatedAt: NOW
      }],
      ["recommendations", "recommendation001", {
        foodId: "food001",
        foodName: "Nasi Putih",
        reason: "Contoh rekomendasi",
        goal: "maintain",
        calories: 130,
        createdAt: NOW,
        expiresAt: NOW
      }]
    ];

    for (const [collection, id, data] of collections) {
      await setDoc(
        doc(database, `users/userA/${collection}/${id}`),
        data
      );

      await setDoc(
        doc(database, `users/userB/${collection}/${id}`),
        data
      );
    }
  });
});

after(async () => {
  if (testEnv) {
    await testEnv.cleanup();
  }
});

// ==========================================
// USER PROFILE
// ==========================================

test("User A boleh membaca profil sendiri", async () => {
  await assertSucceeds(
    getDoc(doc(db(), "users/userA"))
  );
});

test("User A tidak boleh membaca profil User B", async () => {
  await assertFails(
    getDoc(doc(db(), "users/userB"))
  );
});

test("Pengguna tanpa login tidak boleh membaca profil", async () => {
  const database = testEnv.unauthenticatedContext().firestore();

  await assertFails(
    getDoc(doc(database, "users/userA"))
  );
});

// ==========================================
// FOOD LOGS
// ==========================================

test("User boleh membaca Food Log sendiri", async () => {
  await assertSucceeds(
    getDoc(doc(db(), "users/userA/food_logs/log001"))
  );
});

test("User tidak boleh membaca Food Log pengguna lain", async () => {
  await assertFails(
    getDoc(doc(db(), "users/userB/food_logs/log001"))
  );
});

test("User boleh membuat Food Log manual", async () => {
  await assertSucceeds(
    setDoc(
      doc(db(), "users/userA/food_logs/log002"),
      foodLog()
    )
  );
});

test("User tidak boleh membuat Food Log dengan metode AI langsung", async () => {
  const data = foodLog();
  data.inputMethod = "ai";

  await assertFails(
    setDoc(
      doc(db(), "users/userA/food_logs/log003"),
      data
    )
  );
});

test("User boleh mengubah Food Log sendiri", async () => {
  await assertSucceeds(
    updateDoc(
      doc(db(), "users/userA/food_logs/log001"),
      {
        quantity: 2,
        updatedAt: serverTimestamp()
      }
    )
  );
});

test("User boleh menghapus Food Log sendiri", async () => {
  await assertSucceeds(
    deleteDoc(
      doc(db(), "users/userA/food_logs/log001")
    )
  );
});

// ==========================================
// WEIGHT HISTORY
// ==========================================

test("User boleh membaca Weight History sendiri", async () => {
  await assertSucceeds(
    getDoc(doc(db(), "users/userA/weight_history/weight001"))
  );
});

test("User tidak boleh membaca Weight History pengguna lain", async () => {
  await assertFails(
    getDoc(doc(db(), "users/userB/weight_history/weight001"))
  );
});

test("User boleh menambahkan Weight History", async () => {
  await assertSucceeds(
    setDoc(
      doc(db(), "users/userA/weight_history/weight002"),
      weightData()
    )
  );
});

test("User boleh memperbarui Weight History", async () => {
  await assertSucceeds(
    updateDoc(
      doc(db(), "users/userA/weight_history/weight001"),
      {
        weight: 61,
        updatedAt: serverTimestamp()
      }
    )
  );
});

test("User boleh menghapus Weight History", async () => {
  await assertSucceeds(
    deleteDoc(
      doc(db(), "users/userA/weight_history/weight001")
    )
  );
});

// ==========================================
// WATER LOGS
// ==========================================

test("User boleh membaca Water Log sendiri", async () => {
  await assertSucceeds(
    getDoc(doc(db(), "users/userA/water_logs/water001"))
  );
});

test("User tidak boleh membaca Water Log pengguna lain", async () => {
  await assertFails(
    getDoc(doc(db(), "users/userB/water_logs/water001"))
  );
});

test("User boleh menambahkan Water Log", async () => {
  await assertSucceeds(
    setDoc(
      doc(db(), "users/userA/water_logs/water002"),
      waterData()
    )
  );
});

test("User boleh memperbarui Water Log", async () => {
  await assertSucceeds(
    updateDoc(
      doc(db(), "users/userA/water_logs/water001"),
      {
        amountMl: 500,
        updatedAt: serverTimestamp()
      }
    )
  );
});

test("User boleh menghapus Water Log", async () => {
  await assertSucceeds(
    deleteDoc(
      doc(db(), "users/userA/water_logs/water001")
    )
  );
});

// ==========================================
// MEAL PLANS
// ==========================================

test("User boleh membaca Meal Plan sendiri", async () => {
  await assertSucceeds(
    getDoc(doc(db(), "users/userA/meal_plans/plan001"))
  );
});

test("User tidak boleh membaca Meal Plan pengguna lain", async () => {
  await assertFails(
    getDoc(doc(db(), "users/userB/meal_plans/plan001"))
  );
});

test("User boleh membuat Meal Plan", async () => {
  await assertSucceeds(
    setDoc(
      doc(db(), "users/userA/meal_plans/plan002"),
      mealPlanData()
    )
  );
});

test("User boleh memperbarui Meal Plan", async () => {
  await assertSucceeds(
    updateDoc(
      doc(db(), "users/userA/meal_plans/plan001"),
      {
        quantity: 2,
        updatedAt: serverTimestamp()
      }
    )
  );
});

test("User boleh menghapus Meal Plan", async () => {
  await assertSucceeds(
    deleteDoc(
      doc(db(), "users/userA/meal_plans/plan001")
    )
  );
});

// ==========================================
// AI RESULTS
// ==========================================

test("User boleh membaca AI Result sendiri", async () => {
  await assertSucceeds(
    getDoc(doc(db(), "users/userA/ai_results/ai001"))
  );
});

test("User tidak boleh membaca AI Result pengguna lain", async () => {
  await assertFails(
    getDoc(doc(db(), "users/userB/ai_results/ai001"))
  );
});

test("User tidak boleh membuat AI Result", async () => {
  await assertFails(
    setDoc(
      doc(db(), "users/userA/ai_results/ai002"),
      { finalFood: "Nasi Goreng" }
    )
  );
});

test("User boleh mengoreksi AI Result", async () => {
  await assertSucceeds(
    updateDoc(
      doc(db(), "users/userA/ai_results/ai001"),
      {
        correctedFood: "Nasi Goreng",
        finalFood: "Nasi Goreng",
        servingSize: 150,
        calories: 250
      }
    )
  );
});

test("User tidak boleh menghapus AI Result", async () => {
  await assertFails(
    deleteDoc(
      doc(db(), "users/userA/ai_results/ai001")
    )
  );
});

// ==========================================
// DAILY TARGETS
// ==========================================

test("User boleh membaca Daily Target sendiri", async () => {
  await assertSucceeds(
    getDoc(doc(db(), `users/userA/daily_targets/${TODAY}`))
  );
});

test("User tidak boleh mengubah Daily Target", async () => {
  await assertFails(
    updateDoc(
      doc(db(), `users/userA/daily_targets/${TODAY}`),
      { calorieTarget: 2500 }
    )
  );
});

// ==========================================
// DAILY SUMMARIES
// ==========================================

test("User boleh membaca Daily Summary sendiri", async () => {
  await assertSucceeds(
    getDoc(doc(db(), `users/userA/daily_summaries/${TODAY}`))
  );
});

test("User tidak boleh mengubah Daily Summary", async () => {
  await assertFails(
    updateDoc(
      doc(db(), `users/userA/daily_summaries/${TODAY}`),
      { totalCalories: 1500 }
    )
  );
});

// ==========================================
// RECOMMENDATIONS
// ==========================================

test("User boleh membaca Recommendations sendiri", async () => {
  await assertSucceeds(
    getDoc(
      doc(db(), "users/userA/recommendations/recommendation001")
    )
  );
});

test("User tidak boleh membuat Recommendation", async () => {
  await assertFails(
    setDoc(
      doc(db(), "users/userA/recommendations/recommendation002"),
      { foodName: "Salad" }
    )
  );
});

// ==========================================
// FOOD ITEMS
// ==========================================

test("User login boleh membaca Food Items", async () => {
  await assertSucceeds(
    getDoc(doc(db(), "food_items/food001"))
  );
});

test("User tidak boleh mengubah Food Items", async () => {
  await assertFails(
    updateDoc(
      doc(db(), "food_items/food001"),
      { name: "Nasi Goreng" }
    )
  );
});

// ==========================================
// FINAL SECURITY RULES AUDIT - TES TAMBAHAN
// ==========================================

test("User tidak boleh mengubah UID pada profil sendiri", async () => {
  await assertFails(
    updateDoc(
      doc(db(), "users/userA"),
      {
        uid: "userB",
        updatedAt: serverTimestamp()
      }
    )
  );
});

test("User tidak boleh mengubah status AI Result", async () => {
  await assertFails(
    updateDoc(
      doc(db(), "users/userA/ai_results/ai001"),
      { status: "failed" }
    )
  );
});

test("User tidak boleh mengubah createdAt AI Result", async () => {
  await assertFails(
    updateDoc(
      doc(db(), "users/userA/ai_results/ai001"),
      { createdAt: serverTimestamp() }
    )
  );
});

test("Food Log menolak format localDate yang salah", async () => {
  const data = foodLog();
  data.localDate = "22-12-2026";

  await assertFails(
    setDoc(
      doc(db(), "users/userA/food_logs/log-invalid-date"),
      data
    )
  );
});

test("Food Log menolak format timezoneId yang salah", async () => {
  const data = foodLog();
  data.timezoneId = "Asia Jakarta";

  await assertFails(
    setDoc(
      doc(db(), "users/userA/food_logs/log-invalid-timezone"),
      data
    )
  );
});
