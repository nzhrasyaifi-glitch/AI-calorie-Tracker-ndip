import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';

class WaterLogEntry {
  final String time;
  final String label;
  final int amountMl;

  const WaterLogEntry({
    required this.time,
    required this.label,
    required this.amountMl,
  });
}

class WeightLogEntry {
  final String date;
  final String note;
  final double weightKg;

  const WeightLogEntry({
    required this.date,
    required this.note,
    required this.weightKg,
  });
}

class AppState extends ChangeNotifier {
  UserProfileModel profile = UserProfileModel(
    name: 'Nadya Putri',
    email: 'nadya.putri@email.com',
    age: 26,
    gender: 'Wanita',
    heightCm: 162,
    weightKg: 62.0,
    activityLevel: 'Cukup Aktif',
    goal: 'Menurunkan Berat Badan',
    targetWeightKg: 56.0,
  );

  bool reminderEnabled = true;
  double initialWeightKg = 65.0;
  int waterMl = 1500;
  final int waterTargetMl = 2000;

  final List<WaterLogEntry> waterLogs = [
    const WaterLogEntry(
      time: '14:15 WIB',
      label: 'Botol Minum',
      amountMl: 500,
    ),
    const WaterLogEntry(
      time: '11:30 WIB',
      label: 'Gelas Sedang',
      amountMl: 250,
    ),
    const WaterLogEntry(
      time: '09:00 WIB',
      label: 'Gelas Sedang',
      amountMl: 250,
    ),
    const WaterLogEntry(
      time: '06:30 WIB',
      label: 'Bangun Tidur',
      amountMl: 500,
    ),
  ];

  final List<WeightLogEntry> weightLogs = [
    const WeightLogEntry(
      date: '9 Des 2026',
      note: 'Turun 0,8 kg dari minggu lalu',
      weightKg: 62.0,
    ),
    const WeightLogEntry(
      date: '2 Des 2026',
      note: 'Turun 1,3 kg',
      weightKg: 62.8,
    ),
    const WeightLogEntry(
      date: '25 Nov 2026',
      note: 'Berat awal',
      weightKg: 65.0,
    ),
  ];

  final List<FoodItemModel> foodLogs = [
    const FoodItemModel(
      id: '1',
      name: 'Nasi Goreng Kampung + Telur',
      portion: '1 piring (250 g)',
      calories: 480,
      protein: 15,
      carbs: 58,
      fat: 18,
      mealCategory: 'Sarapan',
      time: '07:30 WIB',
    ),
    const FoodItemModel(
      id: '2',
      name: 'Ayam Geprek Dada',
      portion: '1 potong (140 g)',
      calories: 380,
      protein: 34,
      carbs: 24,
      fat: 12,
      mealCategory: 'Makan Siang',
      time: '12:45 WIB',
    ),
    const FoodItemModel(
      id: '3',
      name: 'Nasi Putih & Lalap Sayur',
      portion: '1 centong penuh (150 g)',
      calories: 240,
      protein: 15,
      carbs: 46,
      fat: 4,
      mealCategory: 'Makan Siang',
      time: '12:45 WIB',
    ),
  ];

  // Kalkulasi Kalori & Makro Harian
  int get targetCalories => profile.dailyCalorieTarget;

  int get consumedCalories =>
      foodLogs.fold(0, (sum, item) => sum + item.calories);

  int get remainingCalories {
    final diff = targetCalories - consumedCalories;
    return diff < 0 ? 0 : diff;
  }

  double get calorieProgress =>
      (consumedCalories / targetCalories).clamp(0.0, 1.0);

  int get totalProtein => foodLogs.fold(0, (sum, item) => sum + item.protein);
  int get totalCarbs => foodLogs.fold(0, (sum, item) => sum + item.carbs);
  int get totalFat => foodLogs.fold(0, (sum, item) => sum + item.fat);

  int get targetProtein => ((targetCalories * 0.23) / 4).round();
  int get targetCarbs => ((targetCalories * 0.45) / 4).round();
  int get targetFat => ((targetCalories * 0.30) / 9).round();

  int get waterGlasses => (waterMl / 250).floor();

  double get weightDifference => profile.weightKg - initialWeightKg;

  void updateProfile(UserProfileModel newProfile) {
    profile = newProfile;
    initialWeightKg = newProfile.weightKg + 3.0;
    notifyListeners();
  }

  void saveEditedProfile({
    required String name,
    required int age,
    required String gender,
    required double heightCm,
    required double weightKg,
    required String activityLevel,
  }) {
    profile.name = name;
    profile.age = age;
    profile.gender = gender;
    profile.heightCm = heightCm;
    profile.weightKg = weightKg;
    profile.activityLevel = activityLevel;
    notifyListeners();
  }

  void toggleReminder() {
    reminderEnabled = !reminderEnabled;
    notifyListeners();
  }

  void addFood(FoodItemModel food) {
    foodLogs.add(food);
    notifyListeners();
  }

  void addWater(int amountMl, {String label = 'Gelas Sedang'}) {
    waterMl += amountMl;
    final now = TimeOfDay.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    waterLogs.insert(
      0,
      WaterLogEntry(
        time: '$hour:$minute WIB',
        label: label,
        amountMl: amountMl,
      ),
    );
    notifyListeners();
  }

  void updateCurrentWeight(double newWeight) {
    final diff = newWeight - profile.weightKg;
    final String noteText = diff < 0
        ? 'Turun ${diff.abs().toStringAsFixed(1).replaceAll('.', ',')} kg dari catatan terakhir'
        : diff > 0
        ? 'Naik ${diff.toStringAsFixed(1).replaceAll('.', ',')} kg dari catatan terakhir'
        : 'Berat badan stabil';

    profile.weightKg = newWeight;
    weightLogs.insert(
      0,
      WeightLogEntry(
        date: '12 Des 2026',
        note: noteText,
        weightKg: newWeight,
      ),
    );
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope tidak ditemukan di widget tree');
    return scope!.notifier!;
  }
}