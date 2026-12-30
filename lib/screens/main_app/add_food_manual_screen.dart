import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';

class AddFoodManualScreen extends StatefulWidget {
  final String initialCategory;

  const AddFoodManualScreen({
    super.key,
    this.initialCategory = 'Makan Malam',
  });

  @override
  State<AddFoodManualScreen> createState() => _AddFoodManualScreenState();
}

class _AddFoodManualScreenState extends State<AddFoodManualScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _portionController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();

  late String _selectedCategory;

  final List<String> _categories = const [
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Camilan',
  ];

  final List<_QuickFoodPreset> _quickPresets = const [
    _QuickFoodPreset(
      name: 'Nasi Putih',
      portion: '1 centong (150 g)',
      calories: 204,
      protein: 4,
      carbs: 44,
      fat: 0,
    ),
    _QuickFoodPreset(
      name: 'Telur Dadar',
      portion: '1 butir (65 g)',
      calories: 93,
      protein: 6,
      carbs: 1,
      fat: 7,
    ),
    _QuickFoodPreset(
      name: 'Sayur Bayam',
      portion: '1 mangkuk (150 g)',
      calories: 55,
      protein: 3,
      carbs: 9,
      fat: 1,
    ),
    _QuickFoodPreset(
      name: 'Ayam Geprek',
      portion: '1 potong (140 g)',
      calories: 380,
      protein: 34,
      carbs: 24,
      fat: 12,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _portionController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  void _applyPreset(_QuickFoodPreset preset) {
    setState(() {
      _nameController.text = preset.name;
      _portionController.text = preset.portion;
      _caloriesController.text = preset.calories.toString();
      _proteinController.text = preset.protein.toString();
      _carbsController.text = preset.carbs.toString();
      _fatController.text = preset.fat.toString();
    });
  }

  void _saveFood() {
    if (_formKey.currentState!.validate()) {
      final newFood = FoodItemModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        portion: _portionController.text.trim().isEmpty
            ? '1 porsi'
            : _portionController.text.trim(),
        calories: int.parse(_caloriesController.text.trim()),
        protein: int.tryParse(_proteinController.text.trim()) ?? 0,
        carbs: int.tryParse(_carbsController.text.trim()) ?? 0,
        fat: int.tryParse(_fatController.text.trim()) ?? 0,
        mealCategory: _selectedCategory,
        time: 'Baru saja',
      );

      AppStateScope.of(context).addFood(newFood);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${newFood.name} ditambahkan ke $_selectedCategory!'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Form(
            key: _formKey,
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
                      'Tambah Makanan Manual',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Isi Cepat Menu Populer
                const Text(
                  'Isi Cepat Menu Populer',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickPresets.map((preset) {
                    return ActionChip(
                      label: Text(
                        preset.name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      backgroundColor: AppColors.primaryLight,
                      side: const BorderSide(color: AppColors.primaryBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onPressed: () => _applyPreset(preset),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Kategori Waktu Makan (Grid 2x2)
                const Text(
                  'Kategori Waktu Makan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 3.6,
                  children: _categories.map((category) {
                    final bool isSelected = _selectedCategory == category;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryLight
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Nama Makanan / Minuman
                const Text(
                  'Nama Makanan / Minuman',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Sayur Bening Bayam',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama makanan wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Baris Ukuran Porsi & Kalori
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ukuran Porsi',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _portionController,
                            decoration: const InputDecoration(
                              hintText: '1 mangkuk (150 g)',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kalori (kkal)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _caloriesController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.carbsOrange,
                            ),
                            decoration: const InputDecoration(hintText: '55'),
                            validator: (value) {
                              final cal = int.tryParse(value ?? '');
                              if (cal == null || cal <= 0) {
                                return 'Wajib > 0';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Kandungan Nutrisi (Opsional)
                const Text(
                  'Kandungan Nutrisi (Opsional)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _NutrientInput(
                        label: 'Protein (g)',
                        labelColor: AppColors.primary,
                        controller: _proteinController,
                        hint: '3',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _NutrientInput(
                        label: 'Karbo (g)',
                        labelColor: AppColors.carbsOrange,
                        controller: _carbsController,
                        hint: '9',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _NutrientInput(
                        label: 'Lemak (g)',
                        labelColor: AppColors.textPrimary,
                        controller: _fatController,
                        hint: '1',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),

                // Tombol Simpan
                ElevatedButton.icon(
                  onPressed: _saveFood,
                  icon: const Icon(Icons.bookmark_added_outlined, size: 20),
                  label: const Text('Simpan ke Food Journal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NutrientInput extends StatelessWidget {
  final String label;
  final Color labelColor;
  final TextEditingController controller;
  final String hint;

  const _NutrientInput({
    required this.label,
    required this.labelColor,
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

class _QuickFoodPreset {
  final String name;
  final String portion;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;

  const _QuickFoodPreset({
    required this.name,
    required this.portion,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}
