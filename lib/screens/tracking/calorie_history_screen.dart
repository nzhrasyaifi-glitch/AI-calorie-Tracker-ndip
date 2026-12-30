import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';

class CalorieHistoryScreen extends StatefulWidget {
  const CalorieHistoryScreen({super.key});

  @override
  State<CalorieHistoryScreen> createState() => _CalorieHistoryScreenState();
}

class _CalorieHistoryScreenState extends State<CalorieHistoryScreen> {
  int _selectedDayIndex = 6; // Hari terakhir (Sab, 12 Des)

  final List<_DailyCalorieRecord> _weeklyRecords = const [
    _DailyCalorieRecord(
      shortDay: 'Min',
      dateNum: '6',
      fullDateLabel: 'Minggu, 6 Des',
      calories: 1420,
      meals: [
        _MealSummary('Bubur Ayam Komplit', 'Sarapan • 08:00 WIB', 390),
        _MealSummary('Soto Ayam & Nasi', 'Makan Siang • 13:00 WIB', 540),
        _MealSummary('Pecel Sayur & Tempe', 'Makan Malam • 19:00 WIB', 490),
      ],
    ),
    _DailyCalorieRecord(
      shortDay: 'Sen',
      dateNum: '7',
      fullDateLabel: 'Senin, 7 Des',
      calories: 1610,
      meals: [
        _MealSummary('Roti Gandum & Telur', 'Sarapan • 07:15 WIB', 360),
        _MealSummary('Nasi Padang Ayam Bakar', 'Makan Siang • 12:30 WIB', 720),
        _MealSummary('Capcay Kuah & Tahu', 'Makan Malam • 19:15 WIB', 530),
      ],
    ),
    _DailyCalorieRecord(
      shortDay: 'Sel',
      dateNum: '8',
      fullDateLabel: 'Selasa, 8 Des',
      calories: 1850, // Melebihi target -> batang oranye
      meals: [
        _MealSummary('Nasi Uduk & Ayam Goreng', 'Sarapan • 07:30 WIB', 650),
        _MealSummary('Mie Ayam Bakso', 'Makan Siang • 13:00 WIB', 680),
        _MealSummary('Martabak Manis (2 ptg)', 'Camilan • 20:00 WIB', 520),
      ],
    ),
    _DailyCalorieRecord(
      shortDay: 'Rab',
      dateNum: '9',
      fullDateLabel: 'Rabu, 9 Des',
      calories: 1520,
      meals: [
        _MealSummary('Oatmeal & Pisang', 'Sarapan • 07:30 WIB', 340),
        _MealSummary('Ikan Kembung Bakar & Nasi', 'Makan Siang • 12:45 WIB', 610),
        _MealSummary('Sup Ayam Sayuran', 'Makan Malam • 19:00 WIB', 570),
      ],
    ),
    _DailyCalorieRecord(
      shortDay: 'Kam',
      dateNum: '10',
      fullDateLabel: 'Kamis, 10 Des',
      calories: 1590,
      meals: [
        _MealSummary('Telur Dadar & Nasi Merah', 'Sarapan • 07:30 WIB', 380),
        _MealSummary('Ayam Geprek & Nasi Putih', 'Makan Siang • 12:30 WIB', 590),
        _MealSummary('Rendang Sapi & Sayur Bayam', 'Makan Malam • 19:00 WIB', 620),
      ],
    ),
    _DailyCalorieRecord(
      shortDay: 'Jum',
      dateNum: '11',
      fullDateLabel: 'Jumat, 11 Des',
      calories: 1480,
      meals: [
        _MealSummary('Lontong Sayur', 'Sarapan • 07:45 WIB', 430),
        _MealSummary('Pepes Ikan & Nasi Merah', 'Makan Siang • 13:15 WIB', 550),
        _MealSummary('Gado-gado Sayur', 'Makan Malam • 19:00 WIB', 500),
      ],
    ),
    _DailyCalorieRecord(
      shortDay: 'Sab',
      dateNum: '12',
      fullDateLabel: 'Sabtu, 12 Des (Hari Ini)',
      calories: 1100,
      meals: [], // Akan mengambil data live dari AppState
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final int targetCal = state.targetCalories;

    // Sinkronkan kalori hari ini dengan AppState
    final List<int> dailyCalories = _weeklyRecords.asMap().entries.map((entry) {
      if (entry.key == _weeklyRecords.length - 1) {
        return state.consumedCalories;
      }
      return entry.value.calories;
    }).toList();

    final int avgCalories =
    (dailyCalories.reduce((a, b) => a + b) / dailyCalories.length).round();

    final selectedRecord = _weeklyRecords[_selectedDayIndex];
    final bool isToday = _selectedDayIndex == _weeklyRecords.length - 1;
    final int selectedTotalCal =
    isToday ? state.consumedCalories : selectedRecord.calories;

    final List<_MealSummary> displayedMeals = isToday
        ? state.foodLogs
        .map(
          (f) => _MealSummary(
        f.name,
        '${f.mealCategory} • ${f.time}',
        f.calories,
      ),
    )
        .toList()
        : selectedRecord.meals;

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
                  const Expanded(
                    child: Text(
                      'Riwayat Kalori',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Des 2026',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Pemilih Tanggal Horizontal
              SizedBox(
                height: 68,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _weeklyRecords.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = _weeklyRecords[index];
                    final bool isSelected = _selectedDayIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedDayIndex = index;
                        });
                      },
                      child: Container(
                        width: 52,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item.shortDay,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white70
                                    : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.dateNum,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Kartu Grafik Kalori Mingguan
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Grafik Kalori Mingguan',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Rata-rata ${UserProfileModel.formatNumber(avgCalories)} kcal / hari',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Target ${UserProfileModel.formatNumber(targetCal)}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Diagram Batang 7 Hari
                    SizedBox(
                      height: 145,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(_weeklyRecords.length, (index) {
                          final int cal = dailyCalories[index];
                          final bool isOverTarget = cal > targetCal;
                          final bool isSelected = _selectedDayIndex == index;
                          final double maxScale =
                          (targetCal * 1.25).clamp(2000, 4000).toDouble();
                          final double barHeight =
                          ((cal / maxScale) * 110).clamp(24.0, 115.0);

                          Color barColor;
                          if (isOverTarget) {
                            barColor = AppColors.carbsOrange;
                          } else if (isSelected) {
                            barColor = AppColors.primary;
                          } else {
                            barColor = AppColors.primary.withValues(alpha: 0.65);
                          }

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedDayIndex = index;
                              });
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  width: 28,
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    color: barColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _weeklyRecords[index].shortDay,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Kartu Rincian Catatan Hari Terpilih
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Catatan ${selectedRecord.fullDateLabel}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${UserProfileModel.formatNumber(selectedTotalCal)} kcal',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 12),
                    if (displayedMeals.isEmpty)
                      const Text(
                        'Belum ada catatan makanan pada tanggal ini.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      )
                    else
                      ...displayedMeals.map((meal) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      meal.name,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      meal.subtitle,
                                      style: const TextStyle(
                                        fontSize: 11,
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
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.carbsOrange,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyCalorieRecord {
  final String shortDay;
  final String dateNum;
  final String fullDateLabel;
  final int calories;
  final List<_MealSummary> meals;

  const _DailyCalorieRecord({
    required this.shortDay,
    required this.dateNum,
    required this.fullDateLabel,
    required this.calories,
    required this.meals,
  });
}

class _MealSummary {
  final String name;
  final String subtitle;
  final int calories;

  const _MealSummary(this.name, this.subtitle, this.calories);
}
