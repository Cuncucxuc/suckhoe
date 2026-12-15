import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/water_intake_viewmodel.dart';
import '../../../viewmodels/exercise_viewmodel.dart';
import '../../../viewmodels/meal_viewmodel.dart';
import '../../../viewmodels/weekly_stats_viewmodel.dart';
import '../widgets/weekly_consumption_card.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});
  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    if (!mounted) return;
    final userId = context.read<AuthViewModel>().user?.uid;
    if (userId == null) return;
    context.read<WaterIntakeViewModel>().loadEntries(userId);
    context.read<ExerciseViewModel>().loadExercises(userId);
    context.read<MealViewModel>().loadMeals(userId);
    context.read<WeeklyStatsViewModel>().loadWeek(userId);
  }

  Future<void> _openAndRefresh(String route) async {
    await context.push(route);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final water = context.watch<WaterIntakeViewModel>();
    final exercise = context.watch<ExerciseViewModel>();
    final meals = context.watch<MealViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Hoạt động')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ActivityCard(
            icon: Icons.water_drop_rounded,
            color: AppColors.water,
            title: 'Nước uống',
            value: '${water.totalMlToday} / ${water.dailyGoalMl} ml',
            progress: water.progressPercent,
            onTap: () => _openAndRefresh('/home/water'),
          ),
          const SizedBox(height: 12),
          _ActivityCard(
            icon: Icons.directions_run_rounded,
            color: AppColors.exercise,
            title: 'Luyện tập',
            value: '${exercise.totalMinutesToday} phút · ${exercise.totalCaloriesToday} kcal',
            progress: (exercise.totalMinutesToday / 30).clamp(0.0, 1.0),
            onTap: () => _openAndRefresh('/home/exercise'),
          ),
          const SizedBox(height: 12),
          _ActivityCard(
            icon: Icons.restaurant_rounded,
            color: AppColors.nutrition,
            title: 'Dinh dưỡng',
            value: '${meals.totalCaloriesToday.toStringAsFixed(0)} kcal đã ghi nhận',
            progress: (meals.totalCaloriesToday / 2000).clamp(0.0, 1.0),
            onTap: () => _openAndRefresh('/home/nutrition'),
          ),
          const SizedBox(height: 18),
          const WeeklyConsumptionCard(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final double progress;
  final VoidCallback onTap;

  const _ActivityCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (progress.clamp(0.0, 1.0) * 100).round();
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
            boxShadow: AppColors.softShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTextStyles.titleLarge),
                        const SizedBox(height: 2),
                        Text(value, style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$pct%',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: color.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
