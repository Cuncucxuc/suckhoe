import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/health_calculator.dart';
import '../../../models/health_profile_model.dart';
import '../../../viewmodels/health_profile_viewmodel.dart';

class HealthProfileListScreen extends StatelessWidget {
  const HealthProfileListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HealthProfileViewModel>();
    final profile = vm.selectedProfile ?? (vm.profiles.isNotEmpty ? vm.profiles.first : null);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Hồ sơ sức khỏe của tôi'),
        actions: [
          if (profile != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Chỉnh sửa hồ sơ',
              onPressed: () => context.push('/home/profiles/edit/${profile.id}'),
            ),
        ],
      ),
      body: profile == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        size: 40,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Chưa có hồ sơ sức khỏe cá nhân',
                      style: AppTextStyles.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nhập chiều cao, cân nặng và thông tin cơ bản để tính BMI và mục tiêu nước uống hàng ngày.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Tạo hồ sơ của tôi'),
                      onPressed: () => context.push('/home/profiles/add'),
                    ),
                  ],
                ),
              ),
            )
          : _PersonalProfileBody(profile: profile),
    );
  }
}

class _PersonalProfileBody extends StatelessWidget {
  final HealthProfileModel profile;

  const _PersonalProfileBody({required this.profile});

  @override
  Widget build(BuildContext context) {
    final bmi = profile.bmi;
    final bmiCategory = HealthCalculator.getBMICategory(bmi);
    final waterTarget = HealthCalculator.getRecommendedWater(profile.weight).round();
    final initial = profile.fullName.isNotEmpty
        ? profile.fullName.substring(0, 1).toUpperCase()
        : 'H';
    final dob =
        '${profile.dateOfBirth.day.toString().padLeft(2, '0')}/${profile.dateOfBirth.month.toString().padLeft(2, '0')}/${profile.dateOfBirth.year}';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.coloredShadow(AppColors.primary),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white.withValues(alpha: 0.22),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${profile.age} tuổi · ${profile.gender == 'male' ? 'Nam' : 'Nữ'} · Nhóm máu ${profile.bloodType}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                label: 'Chiều cao',
                value: '${profile.height.toStringAsFixed(0)} cm',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricTile(
                label: 'Cân nặng',
                value: '${profile.weight.toStringAsFixed(1)} kg',
                color: AppColors.water,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricTile(
                label: 'BMI',
                value: bmi.toStringAsFixed(1),
                subValue: bmiCategory,
                color: AppColors.bmi,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
            boxShadow: AppColors.softShadow,
          ),
          child: Column(
            children: [
              _InfoRow(icon: Icons.cake_outlined, label: 'Ngày sinh', value: dob),
              const Divider(height: 20),
              _InfoRow(
                icon: Icons.bloodtype_outlined,
                label: 'Nhóm máu',
                value: profile.bloodType,
              ),
              const Divider(height: 20),
              _InfoRow(
                icon: Icons.water_drop_outlined,
                label: 'Nước khuyến nghị',
                value: '$waterTarget ml / ngày',
              ),
              if (profile.emergencyContact != null &&
                  profile.emergencyContact!.isNotEmpty) ...[
                const Divider(height: 20),
                _InfoRow(
                  icon: Icons.contact_emergency_outlined,
                  label: 'Liên hệ khẩn cấp',
                  value: profile.emergencyPhone != null &&
                          profile.emergencyPhone!.isNotEmpty
                      ? '${profile.emergencyContact} · ${profile.emergencyPhone}'
                      : profile.emergencyContact!,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () => context.push('/home/profiles/edit/${profile.id}'),
          icon: const Icon(Icons.edit_rounded),
          label: const Text('Chỉnh sửa hồ sơ'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String? subValue;
  final Color color;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
    this.subValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subValue != null) ...[
            const SizedBox(height: 2),
            Text(
              subValue!,
              style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
        Text(
          value,
          style: AppTextStyles.titleMedium.copyWith(fontSize: 14),
        ),
      ],
    );
  }
}
