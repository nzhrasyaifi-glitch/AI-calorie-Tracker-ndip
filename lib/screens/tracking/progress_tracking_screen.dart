import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';

class ProgressTrackingScreen extends StatelessWidget {
  const ProgressTrackingScreen({super.key});

  void _showUpdateWeightDialog(BuildContext context, AppState state) {
    final controller = TextEditingController(
      text: state.profile.weightKg.toStringAsFixed(1),
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Perbarui Berat Badan',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Berat Badan Saat Ini (kg)',
              hintText: 'Contoh: 61.5',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(
                  controller.text.replaceAll(',', '.').trim(),
                );
                if (val != null && val >= 30 && val <= 300) {
                  state.updateCurrentWeight(val);
                  Navigator.pop(dialogContext);
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(100, 42),
              ),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final double initialW = state.initialWeightKg;
    final double currentW = state.profile.weightKg;
    final double targetW = state.profile.targetWeightKg;

    final double totalGoalDiff = (initialW - targetW).abs();
    final double achievedDiff = (initialW - currentW).abs();
    final double progressRatio = totalGoalDiff > 0
        ? (achievedDiff / totalGoalDiff).clamp(0.0, 1.0)
        : 1.0;
    final int percentAchieved = (progressRatio * 100).round();
    final double remainingKg = (currentW - targetW).abs();

    final List<double> chartWeights = state.weightLogs
        .take(4)
        .map((e) => e.weightKg)
        .toList()
        .reversed
        .toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progress Tracking',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Perkembangan Berat Badan',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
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
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$percentAchieved% Tercapai',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 3 Kartu Stat Berat (Berat Awal, Saat Ini, Target)
            Row(
              children: [
                Expanded(
                  child: _WeightStatBox(
                    label: 'Berat Awal',
                    value: '${initialW.toStringAsFixed(1).replaceAll('.', ',')} kg',
                    isHighlighted: false,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _WeightStatBox(
                    label: 'Saat Ini',
                    value: '${currentW.toStringAsFixed(1).replaceAll('.', ',')} kg',
                    isHighlighted: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _WeightStatBox(
                    label: 'Target',
                    value: '${targetW.toStringAsFixed(1).replaceAll('.', ',')} kg',
                    isHighlighted: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Kartu Progres Menuju Target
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
                      const Text(
                        'Progres Menuju Target',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '-${achievedDiff.toStringAsFixed(1).replaceAll('.', ',')} / -${totalGoalDiff.toStringAsFixed(1).replaceAll('.', ',')} kg',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progressRatio,
                      minHeight: 8,
                      backgroundColor: AppColors.border,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tersisa ${remainingKg.toStringAsFixed(1).replaceAll('.', ',')} kg lagi menuju target ideal.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Kartu Grafik Berat Badan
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
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Grafik Berat Badan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '4 Minggu Terakhir',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 110,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _WeightLineChartPainter(weights: chartWeights),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Kartu Riwayat Pembaruan + Tombol Perbarui Berat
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
                      const Text(
                        'Riwayat Pembaruan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showUpdateWeightDialog(context, state),
                        child: const Text(
                          '+ Perbarui Berat',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 12),
                  ...state.weightLogs.map((log) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  log.date,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  log.note,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${log.weightKg.toStringAsFixed(1).replaceAll('.', ',')} kg',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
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
    );
  }
}

class _WeightStatBox extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlighted;

  const _WeightStatBox({
    required this.label,
    required this.value,
    required this.isHighlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: isHighlighted ? AppColors.primaryLight : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isHighlighted ? AppColors.primaryBorder : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isHighlighted ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isHighlighted ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightLineChartPainter extends CustomPainter {
  final List<double> weights;

  _WeightLineChartPainter({required this.weights});

  @override
  void paint(Canvas canvas, Size size) {
    if (weights.isEmpty) return;

    final linePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final double minW = weights.reduce((a, b) => a < b ? a : b) - 1.0;
    final double maxW = weights.reduce((a, b) => a > b ? a : b) + 1.0;
    final double range = (maxW - minW) == 0 ? 1.0 : (maxW - minW);

    final List<Offset> points = [];
    final double horizontalPadding = 24.0;
    final double usableWidth = size.width - (horizontalPadding * 2);

    for (int i = 0; i < weights.length; i++) {
      final double dx = weights.length == 1
          ? size.width / 2
          : horizontalPadding + (usableWidth * i / (weights.length - 1));
      final double normalized = (weights[i] - minW) / range;
      final double dy = size.height - 20 - (normalized * (size.height - 46));
      points.add(Offset(dx, dy));
    }

    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, linePaint);
    }

    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 5, dotPaint);
      final textPainter = TextPainter(
        text: TextSpan(
          text: weights[i].toStringAsFixed(1).replaceAll('.', ','),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(points[i].dx - (textPainter.width / 2), points[i].dy - 20),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeightLineChartPainter oldDelegate) => true;
}
