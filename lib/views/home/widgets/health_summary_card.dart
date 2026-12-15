import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/health_calculator.dart';
import '../../../models/health_profile_model.dart';

class HealthSummaryCard extends StatelessWidget {
  final HealthProfileModel profile;
  const HealthSummaryCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final bmi = profile.bmi;
    final bmiCategory = HealthCalculator.getBMICategory(bmi);
    final bmiColorStr = HealthCalculator.getBMIColor(bmi);
    final bmiColor = bmiColorStr == 'success'
        ? AppColors.success
        : bmiColorStr == 'warning'
            ? AppColors.warning
            : bmiColorStr == 'error'
                ? AppColors.error
                : AppColors.info;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.softSurfaceGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.3)),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.fullName, style: AppTextStyles.titleLarge),
                    Text('Hồ sơ đang theo dõi', style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: bmiColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  bmiCategory,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: bmiColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _InfoChip(
                label: 'Cân nặng',
                value: '${profile.weight.toStringAsFixed(1)} kg',
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              _InfoChip(
                label: 'Chiều cao',
                value: '${profile.height.toStringAsFixed(0)} cm',
                color: AppColors.secondary,
              ),
              const SizedBox(width: 8),
              _InfoChip(
                label: 'BMI',
                value: HealthCalculator.formatBMI(bmi),
                color: bmiColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTextStyles.titleMedium.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.bodySmall),
          ],
        ),
      ),
    );
  }
}
