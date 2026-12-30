import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/screens/tracking/food_recommendation_screen.dart';

class MealPlannerScreen extends StatelessWidget {
  const MealPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final String targetFormatted = UserProfileModel.formatNumber(
      state.targetCalories,
    );

    final List<_PlannedMeal> plannedMeals = const [
      _PlannedMeal(
        timeLabel: 'Sarapan • 07:30',
        name: 'Telur Dadar & Nasi Merah',
        detail: '1 porsi • Protein 16 g',
        calories: 380,
        icon: Icons.egg_alt_outlined,
      ),
      _PlannedMeal(
        timeLabel: 'Makan Siang • 12:30',
        name: 'Ayam Geprek & Nasi Putih',
        detail: '1 porsi • Protein 34 g',
        calories: 590,
        icon: Icons.kebab_dining_outlined,
      ),
      _PlannedMeal(
        timeLabel: 'Makan Malam • 19:00',
        name: 'Rendang Sapi & Sayur Bayam',
        detail: '1 porsi • Protein 24 g',
        calories: 490,
        icon: Icons.dinner_dining_outlined,
      ),
      _PlannedMeal(
        timeLabel: 'Camilan • 16:00',
        name: 'Tahu Tempe & Pisang',
        detail: '1 porsi • Serat tinggi',
        calories: 160,
        icon: Icons.spa_outlined,
      ),
    ];

    final int totalPlanCalories = plannedMeals.fold(
      0,
          (sum, item) => sum + item.calories,
    );

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        size: 19,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Meal Planner',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Rencana menu sesuai target $targetFormatted kcal',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Kartu Total Estimasi Rencana Hari Ini
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primaryBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Estimasi Rencana Hari Ini',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${UserProfileModel.formatNumber(totalPlanCalories)} kcal',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Sesuai Target',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 4 Kartu Jadwal Makan
              ...plannedMeals.map((meal) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            meal.icon,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                meal.timeLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                meal.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                meal.detail,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${meal.calories} kcal',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.carbsOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),

              // Tombol Lihat Rekomendasi Menu Lainnya
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FoodRecommendationScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Text('Lihat Rekomendasi Menu Lainnya'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlannedMeal {
  final String timeLabel;
  final String name;
  final String detail;
  final int calories;
  final IconData icon;

  const _PlannedMeal({
    required this.timeLabel,
    required this.name,
    required this.detail,
    required this.calories,
    required this.icon,
  });
}
