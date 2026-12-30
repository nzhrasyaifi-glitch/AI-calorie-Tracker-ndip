import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/screens/main_app/add_food_manual_screen.dart';
import 'package:ai_calorie_tracker/screens/main_app/ai_scan_screen.dart';

class FoodJournalScreen extends StatelessWidget {
  const FoodJournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final String consumedText = UserProfileModel.formatNumber(
      state.consumedCalories,
    );
    final String targetText = UserProfileModel.formatNumber(
      state.targetCalories,
    );

    final List<_MealSectionMeta> sections = const [
      _MealSectionMeta(
        title: 'Sarapan',
        icon: Icons.wb_sunny_outlined,
        iconColor: AppColors.primary,
        iconBg: AppColors.primaryLight,
      ),
      _MealSectionMeta(
        title: 'Makan Siang',
        icon: Icons.light_mode_outlined,
        iconColor: AppColors.carbsOrange,
        iconBg: AppColors.carbsLight,
      ),
      _MealSectionMeta(
        title: 'Makan Malam',
        icon: Icons.nights_stay_outlined,
        iconColor: AppColors.textSecondary,
        iconBg: AppColors.background,
      ),
      _MealSectionMeta(
        title: 'Camilan',
        icon: Icons.local_cafe_outlined,
        iconColor: AppColors.primary,
        iconBg: AppColors.primaryLight,
      ),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Judul & Kalori Harian
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Food Journal',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sabtu, 12 Des 2026 • $consumedText / $targetText kcal',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Dua Tombol Aksi (Foto AI & + Tambah Manual)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AiScanScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                    ),
                    icon: const Icon(Icons.camera_alt_outlined, size: 19),
                    label: const Text('Foto AI'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddFoodManualScreen(),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Tambah Manual'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 4 Kartu Kategori Waktu Makan
            ...sections.map((section) {
              final List<FoodItemModel> items = state.foodLogs
                  .where((item) => item.mealCategory == section.title)
                  .toList();
              final int sectionCalories = items.fold(
                0,
                    (sum, item) => sum + item.calories,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Kategori Waktu Makan
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: section.iconBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              section.icon,
                              size: 18,
                              color: section.iconColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              section.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '$sectionCalories kcal',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: sectionCalories > 0
                                  ? AppColors.carbsOrange
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 12),

                      // Daftar Makanan atau Pesan Kosong + Catat
                      if (items.isEmpty)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Belum ada catatan ${section.title.toLowerCase()}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddFoodManualScreen(
                                      initialCategory: section.title,
                                    ),
                                  ),
                                );
                              },
                              child: const Text(
                                '+ Catat',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: items.map((food) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          food.name,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          food.portion,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${food.calories} kcal',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _MealSectionMeta {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;

  const _MealSectionMeta({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
  });
}
