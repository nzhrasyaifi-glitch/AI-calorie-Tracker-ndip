
class UserProfileModel {
  String name;
  String email;
  int age;
  String gender; // 'Wanita' atau 'Pria'
  double heightCm;
  double weightKg;
  String activityLevel;
  String goal;
  double targetWeightKg;

  UserProfileModel({
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    this.goal = 'Menurunkan Berat Badan',
    double? targetWeightKg,
  }) : targetWeightKg = targetWeightKg ?? weightKg;

  // Rumus BMR (Basal Metabolic Rate) Mifflin-St Jeor
  int get bmr {
    final double base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    if (gender == 'Pria') {
      return (base + 5).round();
    } else {
      return (base - 161).round();
    }
  }

  // Pengali berdasarkan tingkat aktivitas fisik
  double get activityMultiplier {
    switch (activityLevel) {
      case 'Sangat Ringan':
        return 1.2;
      case 'Aktivitas Ringan':
        return 1.375;
      case 'Cukup Aktif':
        return 1.55;
      case 'Sangat Aktif':
        return 1.725;
      default:
        return 1.55;
    }
  }

  // Total Daily Energy Expenditure (TDEE)
  int get tdee => (bmr * activityMultiplier).round();

  // Tambahan kalori dari faktor aktivitas fisik
  int get activityCalories => tdee - bmr;

  // Penyesuaian kalori berdasarkan target berat badan
  int get calorieAdjustment {
    switch (goal) {
      case 'Menurunkan Berat Badan':
        return -450;
      case 'Menaikkan Berat Badan':
        return 400;
      default:
        return 0;
    }
  }

  // Target kalori harian akhir (batas aman minimal 1.200 kcal)
  int get dailyCalorieTarget {
    final int result = tdee + calorieAdjustment;
    return result < 1200 ? 1200 : result;
  }

  // Format angka ribuan dengan titik (contoh: 2114 -> 2.114)
  static String formatNumber(int number) {
    final String str = number.toString();
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return str.replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }
}