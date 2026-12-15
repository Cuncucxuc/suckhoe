import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/repositories/health_repository.dart';
import '../../../models/exercise_model.dart';
import '../../../models/family_model.dart';
import '../../../models/family_reminder_model.dart';
import '../../../models/health_profile_model.dart';
import '../../../models/meal_model.dart';
import '../../../models/water_intake_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/family_viewmodel.dart';
import '../../../viewmodels/weekly_stats_viewmodel.dart';
import '../../activity/widgets/weekly_consumption_card.dart';

class FamilyMemberDetailScreen extends StatefulWidget {
  final FamilyMemberModel member;

  const FamilyMemberDetailScreen({super.key, required this.member});

  @override
  State<FamilyMemberDetailScreen> createState() =>
      _FamilyMemberDetailScreenState();
}

class _FamilyMemberDetailScreenState extends State<FamilyMemberDetailScreen> {
  final HealthRepository _healthRepository = HealthRepository();
  late final WeeklyStatsViewModel _weeklyViewModel;

  bool _loadingToday = true;
  double _caloriesInToday = 0;
  int _waterMlToday = 0;
  int _caloriesOutToday = 0;
  int _exerciseMinutesToday = 0;
  HealthProfileModel? _primaryProfile;

  @override
  void initState() {
    super.initState();
    _weeklyViewModel = WeeklyStatsViewModel(repository: _healthRepository);
    _loadMemberData();
  }

  @override
  void dispose() {
    _weeklyViewModel.dispose();
    super.dispose();
  }

  Future<void> _loadMemberData() async {
    setState(() => _loadingToday = true);
    final uid = widget.member.uid;
    final now = DateTime.now();

    try {
      final results = await Future.wait([
        _healthRepository.getMeals(uid, now),
        _healthRepository.getWaterIntake(uid, now),
        _healthRepository.getExercises(uid, date: now),
        _healthRepository.getHealthProfiles(uid),
        _weeklyViewModel.loadWeek(uid),
      ]);

      final meals = results[0] as List<MealModel>;
      final waters = results[1] as List<WaterIntakeModel>;
      final exercises = results[2] as List<ExerciseModel>;
      final profiles = results[3] as List<HealthProfileModel>;

      if (!mounted) return;
      setState(() {
        _caloriesInToday = meals.fold(0.0, (s, m) => s + (m.calories ?? 0));
        _waterMlToday = waters.fold(0, (s, w) => s + w.amountMl);
        _caloriesOutToday = exercises.fold(0, (s, e) => s + (e.caloriesBurned ?? 0));
        _exerciseMinutesToday = exercises.fold(0, (s, e) => s + e.durationMinutes);
        _primaryProfile = profiles.isNotEmpty
            ? profiles.firstWhere((p) => p.isDefault, orElse: () => profiles.first)
            : null;
        _loadingToday = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingToday = false);
    }
  }

  Future<void> _sendReminderDialog({
    required String type,
    required String title,
    required String defaultMessage,
  }) async {
    final sender = context.read<AuthViewModel>().user;
    if (sender == null) return;
    final ctrl = TextEditingController(text: defaultMessage);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Lời nhắn cho con',
            hintText: 'Nhập nội dung nhắc nhở...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Gửi nhắc nhở'),
          ),
        ],
      ),
    );

    final text = ctrl.text.trim();
    ctrl.dispose();

    if (confirmed != true || text.isEmpty || !mounted) return;

    final ok = await context.read<FamilyViewModel>().sendReminderToMember(
          sender: sender,
          toUid: widget.member.uid,
          type: type,
          message: text,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Đã gửi lời nhắc tới ${widget.member.fullName}!'
              : 'Không thể gửi lời nhắc, vui lòng thử lại.',
        ),
        backgroundColor: ok ? AppColors.success : AppColors.error,
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    final currentUid = context.watch<AuthViewModel>().user?.uid;
    final familyVm = context.read<FamilyViewModel>();
    final canRemind = currentUid != null && currentUid != member.uid;
    final initial =
        member.fullName.isNotEmpty ? member.fullName.substring(0, 1).toUpperCase() : '?';

    return ChangeNotifierProvider<WeeklyStatsViewModel>.value(
      value: _weeklyViewModel,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(member.fullName)),
        body: RefreshIndicator(
          onRefresh: _loadMemberData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: AppColors.coloredShadow(AppColors.primary),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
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
                            member.fullName,
                            style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            member.email,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              member.roleLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_primaryProfile != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.divider.withValues(alpha: 0.55),
                    ),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ProfileMetric(
                          label: 'Chiều cao',
                          value: '${_primaryProfile!.height.toStringAsFixed(0)} cm',
                        ),
                      ),
                      Expanded(
                        child: _ProfileMetric(
                          label: 'Cân nặng',
                          value: '${_primaryProfile!.weight.toStringAsFixed(1)} kg',
                        ),
                      ),
                      Expanded(
                        child: _ProfileMetric(
                          label: 'BMI',
                          value: _primaryProfile!.bmi.toStringAsFixed(1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Text('Hôm nay', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 10),
              if (_loadingToday)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _TodayMiniCard(
                        icon: Icons.restaurant_rounded,
                        color: AppColors.nutrition,
                        label: 'Calo nạp',
                        value: '${_caloriesInToday.round()} kcal',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TodayMiniCard(
                        icon: Icons.water_drop_rounded,
                        color: AppColors.water,
                        label: 'Nước uống',
                        value: '$_waterMlToday ml',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TodayMiniCard(
                        icon: Icons.local_fire_department_rounded,
                        color: AppColors.exercise,
                        label: 'Vận động',
                        value: '$_caloriesOutToday kcal',
                        subValue: '$_exerciseMinutesToday phút',
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 18),
              if (canRemind) ...[
                Text('Nhắc nhở nhanh', style: AppTextStyles.headlineSmall),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _sendReminderDialog(
                          type: 'water',
                          title: 'Nhắc uống nước',
                          defaultMessage: 'Con nhớ uống 1 ly nước 250ml ngay nhé!',
                        ),
                        icon: const Icon(Icons.water_drop_rounded, size: 18),
                        label: const Text('Nhắc uống nước'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.water,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _sendReminderDialog(
                          type: 'medicine',
                          title: 'Nhắc uống thuốc',
                          defaultMessage: 'Đến giờ uống thuốc rồi, con nhớ uống đúng giờ nhé!',
                        ),
                        icon: const Icon(Icons.medication_rounded, size: 18),
                        label: const Text('Nhắc uống thuốc'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                StreamBuilder<List<FamilyReminderModel>>(
                  stream: familyVm.watchRemindersForMember(member.uid),
                  builder: (context, snapshot) {
                    final reminders = snapshot.data ?? [];
                    if (reminders.isEmpty) return const SizedBox.shrink();
                    final recent = reminders.take(5).toList();
                    return Column(
                      children: recent.map((r) {
                        final accentColor = r.isWater
                            ? AppColors.water
                            : (r.isMedicine ? AppColors.accent : AppColors.primary);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.divider.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                r.isWater
                                    ? Icons.water_drop_rounded
                                    : Icons.medication_rounded,
                                color: accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.message,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      r.isDone
                                          ? 'Đã hoàn thành lúc ${_formatTime(r.completedAt ?? r.createdAt)}'
                                          : 'Đang chờ con xác nhận · ${_formatTime(r.createdAt)}',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        fontSize: 11,
                                        color: r.isDone
                                            ? AppColors.success
                                            : AppColors.warning,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.onSurfaceVariant,
                                ),
                                onPressed: () => familyVm.deleteReminder(r.id),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
              WeeklyConsumptionCard(targetUserId: member.uid),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMetric extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.titleMedium.copyWith(color: AppColors.primaryDark),
        ),
      ],
    );
  }
}

class _TodayMiniCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String? subValue;

  const _TodayMiniCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.subValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.labelMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subValue != null)
            Text(subValue!, style: AppTextStyles.bodySmall.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}
