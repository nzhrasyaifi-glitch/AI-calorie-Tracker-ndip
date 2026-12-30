import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';

class FoodRecommendationScreen extends StatefulWidget {
  const FoodRecommendationScreen({super.key});

  @override
  State<FoodRecommendationScreen> createState() =>
      _FoodRecommendationScreenState();
}

class _FoodRecommendationScreenState extends State<FoodRecommendationScreen> {
  String _selectedFilter = 'Semua';

  final List<String> _filters = const [
    'Semua',
    'Tinggi Protein',
    'Rendah Kalori',
  ];

  final List<_RecommendedDish> _dishes = const [
    _RecommendedDish(
      tag: 'Cocok untuk Makan Malam',
      name: 'Gado-gado Sayur & Telur Rebus',
      portion: '1 piring (280 g)',
      calories: 320,
      protein: 18,
      carbs: 28,
      fat: 14,
      note: 'Kaya serat sayuran segar.',
      defaultMealCategory: 'Makan Malam',
      filterGroup: 'Rendah Kalori',
      icon: Icons.eco_rounded,
    ),
    _RecommendedDish(
      tag: 'Tinggi Protein',
      name: 'Ayam Geprek Dada & Sayur Lalap',
      portion: '1 porsi (220 g)',
      calories: 380,
      protein: 34,
      carbs: 24,
      fat: 12,
      note: 'Pilihan tepat penuhi target protein.',
      defaultMealCategory: 'Makan Siang',
      filterGroup: 'Tinggi Protein',
      icon: Icons.kebab_dining_rounded,
    ),
    _RecommendedDish(
      tag: 'Menu Sarapan Favorit',
      name: 'Nasi Goreng Kampung & Telur',
      portion: '1 piring (250 g)',
      calories: 480,
      protein: 15,
      carbs: 58,
      fat: 18,
      note: 'Energi seimbang untuk pagi hari.',
      defaultMealCategory: 'Sarapan',
      filterGroup: 'Semua',
      icon: Icons.rice_bowl_rounded,
    ),
  ];

  void _addDishToJournal(BuildContext context, _RecommendedDish dish) {
    final item = FoodItemModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: dish.name,
      portion: dish.portion,
      calories: dish.calories,
      protein: dish.protein,
      carbs: dish.carbs,
      fat: dish.fat,
      mealCategory: dish.defaultMealCategory,
      time: 'Rekomendasi AI',
    );

    AppStateScope.of(context).addFood(item);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${dish.name} ditambahkan ke ${dish.defaultMealCategory}!',
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final String remainingText = UserProfileModel.formatNumber(
      state.remainingCalories,
    );

    final List<_RecommendedDish> filteredDishes = _selectedFilter == 'Semua'
        ? _dishes
        : _dishes.where((d) => d.filterGroup == _selectedFilter).toList();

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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rekomendasi Makanan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sesuai target ${state.profile.goal.toLowerCase()} (Sisa $remainingText kcal)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((filter) {
                    final bool isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            _selectedFilter = filter;
                          });
                        },
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Kartu Daftar Rekomendasi Makanan
              ...filteredDishes.map((dish) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ilustrasi Banner Atas Kartu
                        Container(
                          height: 125,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(17),
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                dish.icon,
                                size: 30,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),

                        // Detail Hidangan
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    dish.tag,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.carbsLight,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${dish.calories} kcal',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.carbsOrange,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                dish.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Protein ${dish.protein} g • Karbo ${dish.carbs} g • Lemak ${dish.fat} g • ${dish.note}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              OutlinedButton(
                                onPressed: () =>
                                    _addDishToJournal(context, dish),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 44),
                                ),
                                child: const Text('Tambah ke Food Journal'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendedDish {
  final String tag;
  final String name;
  final String portion;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String note;
  final String defaultMealCategory;
  final String filterGroup;
  final IconData icon;

  const _RecommendedDish({
    required this.tag,
    required this.name,
    required this.portion,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.note,
    required this.defaultMealCategory,
    required this.filterGroup,
    required this.icon,
  });
}
