import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/family_viewmodel.dart';
import '../../../viewmodels/health_profile_viewmodel.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final profileVm = context.watch<HealthProfileViewModel>();
    final profile = profileVm.selectedProfile ??
        (profileVm.profiles.isNotEmpty ? profileVm.profiles.first : null);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Tài khoản cá nhân')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppColors.coloredShadow(AppColors.primary),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  child: Text(
                    user?.fullName.isNotEmpty == true ? user!.fullName.substring(0, 1).toUpperCase() : 'U',
                    style: AppTextStyles.headlineLarge.copyWith(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName.isNotEmpty == true ? user!.fullName : 'Người dùng',
                        style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '',
                        style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          profile != null
                              ? 'BMI: ${profile.bmi.toStringAsFixed(1)} · ${profile.weight.toStringAsFixed(1)} kg'
                              : 'Chưa cập nhật hồ sơ sức khỏe',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text('Quản lý thông tin', style: AppTextStyles.labelMedium),
          ),
          _MenuItem(
            icon: Icons.badge_outlined,
            label: 'Hồ sơ sức khỏe của tôi',
            subtitle: profile != null
                ? '${profile.height.toStringAsFixed(0)} cm · ${profile.weight.toStringAsFixed(1)} kg · Nhóm máu ${profile.bloodType}'
                : 'Chiều cao, cân nặng, BMI, nhóm máu',
            color: AppColors.bmi,
            onTap: () => context.push('/home/profiles'),
          ),
          _MenuItem(
            icon: Icons.monitor_heart_rounded,
            label: 'Lịch sử chỉ số đo lường',
            subtitle: 'Xem toàn bộ lịch sử đo',
            color: AppColors.heartRate,
            onTap: () => context.push('/home/records'),
          ),
          _MenuItem(
            icon: Icons.alarm_rounded,
            label: 'Nhắc nhở sức khỏe',
            subtitle: 'Quản lý lịch uống thuốc, thể dục',
            color: AppColors.mood,
            onTap: () => context.push('/home/reminders'),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Đăng xuất'),
                content: const Text('Bạn có chắc muốn đăng xuất khỏi tài khoản?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.read<FamilyViewModel>().clear();
                      context.read<AuthViewModel>().logout();
                    },
                    child: const Text('Đăng xuất', style: TextStyle(color: AppColors.error)),
                  ),
                ],
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.6), width: 1.4),
              backgroundColor: AppColors.errorLight.withValues(alpha: 0.4),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Đăng xuất'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
        boxShadow: AppColors.softShadow,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 21),
        ),
        title: Text(label, style: AppTextStyles.titleMedium),
        subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }
}
