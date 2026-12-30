import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';

class CalorieEstimationScreen extends StatefulWidget {
  final String foodName;
  final String basePortionLabel;
  final int baseCalories;
  final int baseProtein;
  final int baseCarbs;
  final int baseFat;

  const CalorieEstimationScreen({
    super.key,
    required this.foodName,
    required this.basePortionLabel,
    required this.baseCalories,
    required this.baseProtein,
    required this.baseCarbs,
    required this.baseFat,
  });

  @override
  State<CalorieEstimationScreen> createState() =>
      _CalorieEstimationScreenState();
}

class _CalorieEstimationScreenState extends State<CalorieEstimationScreen> {
  double _portionMultiplier = 1.0;
  String _selectedCategory = 'Makan Malam';

  final List<String> _categories = const [
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Camilan',
  ];

  void _updatePortion(double delta) {
    setState(() {
      final next = _portionMultiplier + delta;
      if (next >= 0.5 && next <= 5.0) {
        _portionMultiplier = next;
      }
    });
  }

  void _saveToJournal() {
    final int totalCalories = (widget.baseCalories * _portionMultiplier)
        .round();
    final int totalProtein = (widget.baseProtein * _portionMultiplier).round();
    final int totalCarbs = (widget.baseCarbs * _portionMultiplier).round();
    final int totalFat = (widget.baseFat * _portionMultiplier).round();

    final item = FoodItemModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: widget.foodName,
      portion:
      '${_portionMultiplier.toStringAsFixed(1)}x ${widget.basePortionLabel}',
      calories: totalCalories,
      protein: totalProtein,
      carbs: totalCarbs,
      fat: totalFat,
      mealCategory: _selectedCategory,
      time: 'AI Scan',
      isAiDetected: true,
    );

    AppStateScope.of(context).addFood(item);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.foodName} ($totalCalories kcal) disimpan ke $_selectedCategory!',
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Kembali ke halaman utama (Dashboard / Journal)
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final int estCalories = (widget.baseCalories * _portionMultiplier).round();
    final int estProtein = (widget.baseProtein * _portionMultiplier).round();
    final int estCarbs = (widget.baseCarbs * _portionMultiplier).round();
    final int estFat = (widget.baseFat * _portionMultiplier).round();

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
                  const Text(
                    'Estimasi Kalori AI',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Banner Pratinjau Foto Makanan
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primaryBorder),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.dinner_dining_rounded,
                        size: 32,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Foto Hidangan Teranalisis',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Nama Makanan & Badge Terdeteksi AI
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      widget.foodName,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Terdeteksi AI',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Estimasi ukuran porsi: ${widget.basePortionLabel}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // Kartu Sesuaikan Jumlah Porsi (- 1.0 +)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sesuaikan Jumlah Porsi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Koreksi jika porsi lebih kecil/besar',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _CircleStepButton(
                      icon: Icons.remove_rounded,
                      onTap: () => _updatePortion(-0.5),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        _portionMultiplier.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    _CircleStepButton(
                      icon: Icons.add_rounded,
                      isPrimary: true,
                      onTap: () => _updatePortion(0.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Kartu Estimasi Total Kalori & Makro
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primaryBorder),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Estimasi Total Kalori',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '$estCalories ',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.carbsOrange,
                                ),
                              ),
                              const TextSpan(
                                text: 'kcal',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.carbsOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _NutrientSummaryBox(
                            label: 'Protein',
                            value: '$estProtein g',
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _NutrientSummaryBox(
                            label: 'Karbohidrat',
                            value: '$estCarbs g',
                            color: AppColors.carbsOrange,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _NutrientSummaryBox(
                            label: 'Lemak',
                            value: '$estFat g',
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Pilihan Kategori Waktu Makan
              const Text(
                'Simpan ke Kategori Waktu Makan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                items: _categories
                    .map(
                      (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedCategory = val;
                    });
                  }
                },
              ),
              const SizedBox(height: 22),

              // Tombol Simpan ke Food Journal
              ElevatedButton.icon(
                onPressed: _saveToJournal,
                icon: const Icon(Icons.bookmark_added_outlined, size: 20),
                label: const Text('Simpan ke Food Journal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;

  const _CircleStepButton({
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primaryLight : AppColors.background,
          shape: BoxShape.circle,
          border: Border.all(
            color: isPrimary ? AppColors.primaryBorder : AppColors.border,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isPrimary ? AppColors.primary : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _NutrientSummaryBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _NutrientSummaryBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
