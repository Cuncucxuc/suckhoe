import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/family_reminder_model.dart';
import '../../../models/water_intake_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/family_viewmodel.dart';
import '../../../viewmodels/health_profile_viewmodel.dart';
import '../../../viewmodels/water_intake_viewmodel.dart';
import '../../../viewmodels/exercise_viewmodel.dart';
import '../../../viewmodels/weather_viewmodel.dart';
import '../../../viewmodels/weekly_stats_viewmodel.dart';
import '../../activity/widgets/weekly_consumption_card.dart';
import '../widgets/health_summary_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/today_stats_card.dart';
import '../widgets/weather_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    context.read<WeatherViewModel>().loadWeather();
    final userId = context.read<AuthViewModel>().user?.uid;
    final weight = context.read<HealthProfileViewModel>().selectedProfile?.weight;
    if (userId == null) return;
    context.read<WaterIntakeViewModel>().loadEntries(userId, profileWeightKg: weight);
    context.read<ExerciseViewModel>().loadExercises(userId);
    context.read<WeeklyStatsViewModel>().loadWeek(userId);
  }

  Future<void> _quickDrinkFromBanner(WaterIntakeViewModel water) async {
    final userId = context.read<AuthViewModel>().user?.uid;
    if (userId == null) return;
    final profileId = context.read<HealthProfileViewModel>().selectedProfile?.id ?? '';
    await water.addEntry(
      WaterIntakeModel(
        id: '',
        profileId: profileId,
        userId: userId,
        amountMl: water.cupMl,
        drinkType: 'water',
        loggedAt: DateTime.now(),
        createdAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    context.read<WeeklyStatsViewModel>().loadWeek(userId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('💧 Đã ghi nhận +${water.cupMl} ml nước!'),
        backgroundColor: AppColors.water,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _completeParentReminder(
    FamilyReminderModel reminder,
    WaterIntakeViewModel water,
  ) async {
    final familyVm = context.read<FamilyViewModel>();
    await familyVm.completeIncomingReminder(reminder.id);
    if (!mounted) return;
    if (reminder.isWater) {
      await _quickDrinkFromBanner(water);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã xác nhận hoàn thành lời nhắc của phụ huynh!'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final profile = context.watch<HealthProfileViewModel>().selectedProfile;
    final water = context.watch<WaterIntakeViewModel>();
    final exercise = context.watch<ExerciseViewModel>();
    final weatherProvider = context.watch<WeatherViewModel>();
    final weather = weatherProvider.weather;
    final familyReminders = context.watch<FamilyViewModel>().incomingReminders;
    final greeting = _getGreeting();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 174,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.heroGradient),
                child: Stack(
                  children: [
                    Positioned(
                      top: -40,
                      right: -30,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                                  child: Text(
                                    user?.fullName.isNotEmpty == true
                                        ? user!.fullName.substring(0, 1).toUpperCase()
                                        : 'U',
                                    style: AppTextStyles.headlineMedium.copyWith(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        greeting,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: Colors.white.withValues(alpha: 0.85),
                                        ),
                                      ),
                                      Text(
                                        user?.fullName.isNotEmpty == true ? user!.fullName : 'Chào bạn',
                                        style: AppTextStyles.headlineLarge.copyWith(color: Colors.white),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _getFormattedDate(),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: Colors.white.withValues(alpha: 0.92),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => showWeatherCityPicker(context),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.20),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          weather?.weatherIcon ?? Icons.wb_sunny_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          weather != null
                                              ? '${weather.temperature.round()}°C · ${weather.cityName}'
                                              : (weatherProvider.isLoading ? 'Đang tải...' : 'Thời tiết'),
                                          style: AppTextStyles.bodySmall.copyWith(
                                            color: Colors.white.withValues(alpha: 0.95),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 20),
                  ),
                  onPressed: () => context.push('/home/reminders'),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (familyReminders.isNotEmpty) ...[
                    ...familyReminders.map((reminder) {
                      final isWater = reminder.isWater;
                      final gradientColors = isWater
                          ? const [Color(0xFF0369A1), Color(0xFF0EA5E9)]
                          : const [Color(0xFFEA580C), Color(0xFFF97316)];
                      final shadowColor =
                          isWater ? AppColors.water : AppColors.accent;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: gradientColors),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppColors.coloredShadow(shadowColor),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isWater
                                  ? Icons.water_drop_rounded
                                  : Icons.medication_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${reminder.fromName} · ${reminder.typeLabel}',
                                    style: AppTextStyles.titleMedium.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    reminder.message,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: Colors.white.withValues(alpha: 0.92),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () =>
                                  _completeParentReminder(reminder, water),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: gradientColors.first,
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                isWater ? '+${water.cupMl}ml' : 'Đã xong',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  if (water.activeReminderPrompt) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0369A1), Color(0xFF0EA5E9)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: AppColors.coloredShadow(AppColors.water),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.water_drop_rounded, color: Colors.white, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Đến giờ uống nước!',
                                  style: AppTextStyles.titleMedium.copyWith(color: Colors.white),
                                ),
                                Text(
                                  'Uống 1 ly ${water.cupMl} ml nhé',
                                  style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => _quickDrinkFromBanner(water),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF0369A1),
                              minimumSize: const Size(0, 38),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text('Đã uống +${water.cupMl}ml', style: const TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (profile != null) ...[
                    HealthSummaryCard(profile: profile),
                    const SizedBox(height: 16),
                  ],
                  WeatherCard(
                    onPickCity: () => showWeatherCityPicker(context),
                  ),
                  const SizedBox(height: 20),
                  Text('Hôm nay', style: AppTextStyles.headlineSmall),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.push('/home/water'),
                          child: TodayStatsCard(
                            icon: Icons.water_drop_rounded,
                            color: AppColors.water,
                            label: water.nextReminderTime != null && water.reminderEnabled
                                ? 'Nước · Nhắc ${water.nextReminderTime!.hour.toString().padLeft(2, '0')}:${water.nextReminderTime!.minute.toString().padLeft(2, '0')}'
                                : 'Nước uống',
                            value: '${water.totalMlToday}',
                            unit: 'ml',
                            progress: water.progressPercent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.push('/home/exercise'),
                          child: TodayStatsCard(
                            icon: Icons.directions_run_rounded,
                            color: AppColors.exercise,
                            label: 'Vận động',
                            value: '${exercise.totalMinutesToday}',
                            unit: 'phút',
                            progress: (exercise.totalMinutesToday / 30).clamp(0.0, 1.0),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const WeeklyConsumptionCard(),
                  const SizedBox(height: 22),
                  Text('Tính năng chính', style: AppTextStyles.headlineSmall),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.98,
                    children: [
                      QuickActionCard(
                        icon: Icons.monitor_heart_rounded,
                        label: 'Chỉ số',
                        color: AppColors.heartRate,
                        onTap: () => context.push('/home/records'),
                      ),
                      QuickActionCard(
                        icon: Icons.water_drop_rounded,
                        label: 'Nước uống',
                        color: AppColors.water,
                        onTap: () => context.push('/home/water'),
                      ),
                      QuickActionCard(
                        icon: Icons.directions_run_rounded,
                        label: 'Luyện tập',
                        color: AppColors.exercise,
                        onTap: () => context.push('/home/exercise'),
                      ),
                      QuickActionCard(
                        icon: Icons.restaurant_rounded,
                        label: 'Dinh dưỡng',
                        color: AppColors.nutrition,
                        onTap: () => context.push('/home/nutrition'),
                      ),
                      QuickActionCard(
                        icon: Icons.alarm_rounded,
                        label: 'Nhắc nhở',
                        color: AppColors.mood,
                        onTap: () => context.push('/home/reminders'),
                      ),
                      QuickActionCard(
                        icon: Icons.people_rounded,
                        label: 'Hồ sơ',
                        color: AppColors.bmi,
                        onTap: () => context.push('/home/profiles'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getFormattedDate() {
    try {
      return DateFormat('EEEE, dd/MM/yyyy', 'vi').format(DateTime.now());
    } catch (_) {
      final now = DateTime.now();
      return '${now.day}/${now.month}/${now.year}';
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Chào buổi sáng! ☀️';
    if (hour < 18) return 'Chào buổi chiều! 🌤️';
    return 'Chào buổi tối! 🌙';
  }
}
