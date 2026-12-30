
import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/widgets/setup_header.dart';
import 'package:ai_calorie_tracker/screens/main_app/main_nav_screen.dart';
import 'package:ai_calorie_tracker/services/api_service.dart';

class WeightGoalScreen extends StatefulWidget {
  final UserProfileModel profile;

  const WeightGoalScreen({super.key, required this.profile});

  @override
  State<WeightGoalScreen> createState() => _WeightGoalScreenState();
}

class _WeightGoalScreenState extends State<WeightGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _targetWeightController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final double defaultTarget = widget.profile.weightKg > 55
        ? widget.profile.weightKg - 5
        : widget.profile.weightKg;

    _targetWeightController = TextEditingController(
      text: defaultTarget.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _targetWeightController.dispose();
    super.dispose();
  }

  Future<void> _finishSetup() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      widget.profile.targetWeightKg = double.parse(
        _targetWeightController.text.trim(),
      );

      await ApiService.createProfile({
        'name': widget.profile.name,
        'age': widget.profile.age,
        'gender': widget.profile.gender,
        'heightCm': widget.profile.heightCm,
        'weightKg': widget.profile.weightKg,
        'activityLevel': widget.profile.activityLevel,
        'goal': widget.profile.goal,
        'targetWeightKg': widget.profile.targetWeightKg,
      });

      if (!mounted) return;

      AppStateScope.of(context).updateProfile(widget.profile);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const MainNavScreen(),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String tdeeFormatted = UserProfileModel.formatNumber(
      widget.profile.tdee,
    );

    final String targetCalFormatted = UserProfileModel.formatNumber(
      widget.profile.dailyCalorieTarget,
    );

    final List<_GoalOption> goals = [
      _GoalOption(
        title: 'Menurunkan Berat Badan',
        subtitle: 'Defisit kalori sehat -450 kcal/hari',
        icon: Icons.trending_down_rounded,
      ),
      _GoalOption(
        title: 'Mempertahankan Berat Badan',
        subtitle: 'Sesuai TDEE $tdeeFormatted kcal/hari',
        icon: Icons.balance_rounded,
      ),
      _GoalOption(
        title: 'Menaikkan Berat Badan',
        subtitle: 'Surplus kalori bertahap +400 kcal/hari',
        icon: Icons.trending_up_rounded,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SetupHeader(
                  title: 'Target Berat Badan',
                  stepText: 'Langkah 3/3',
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Apa tujuan utama Anda?',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kami akan menyesuaikan target kalori harian berdasarkan TDEE Anda ($tdeeFormatted kcal).',
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ...goals.map((item) {
                          final bool isSelected =
                              widget.profile.goal == item.title;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  widget.profile.goal = item.title;
                                });
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryLight.withValues(
                                          alpha: 0.5,
                                        )
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: isSelected ? 1.6 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.background,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        item.icon,
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.subtitle,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.textHint,
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Berat Saat Ini',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${widget.profile.weightKg.toStringAsFixed(1)} kg',
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Target Berat (kg)',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        TextFormField(
                                          controller: _targetWeightController,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          decoration: const InputDecoration(
                                            contentPadding: EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                          ),
                                          validator: (value) {
                                            final target = double.tryParse(
                                              value ?? '',
                                            );

                                            if (target == null ||
                                                target < 30 ||
                                                target > 300) {
                                              return '30–300 kg';
                                            }

                                            return null;
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.carbsLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.flag_rounded,
                                      color: AppColors.carbsOrange,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    const Expanded(
                                      child: Text(
                                        'Target Kalori Harian',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.carbsOrange,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '$targetCalFormatted kcal',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.carbsOrange,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _isSaving ? null : _finishSetup,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isSaving
                            ? 'Menyimpan Profil...'
                            : 'Simpan & Masuk Dashboard',
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.check_rounded, size: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalOption {
  final String title;
  final String subtitle;
  final IconData icon;

  const _GoalOption({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}
