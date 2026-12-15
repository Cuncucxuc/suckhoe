import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/guided_workout_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/exercise_viewmodel.dart';
import 'guided_workout_screen.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});
  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  String _selectedIntensity = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthViewModel>().user?.uid;
      if (userId != null) context.read<ExerciseViewModel>().loadExercises(userId);
    });
  }

  List<GuidedWorkout> get _filteredWorkouts {
    if (_selectedIntensity == 'all') return GuidedWorkout.presets;
    return GuidedWorkout.presets
        .where((w) => w.intensity == _selectedIntensity)
        .toList();
  }

  void _openGuidedWorkout(GuidedWorkout workout) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GuidedWorkoutScreen(workout: workout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exercise = context.watch<ExerciseViewModel>();
    final goalMinutes = 30;
    final progress = (exercise.totalMinutesToday / goalMinutes).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Luyện tập & Vận động'),
        actions: [
          IconButton(
            tooltip: 'Ghi bài tập thủ công',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/home/exercise/add'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Thời gian',
                  value: '${exercise.totalMinutesToday}',
                  unit: 'phút',
                  color: AppColors.exercise,
                  icon: Icons.timer_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Calories',
                  value: '${exercise.totalCaloriesToday}',
                  unit: 'kcal',
                  color: AppColors.nutrition,
                  icon: Icons.local_fire_department_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
              boxShadow: AppColors.softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mục tiêu hôm nay ($goalMinutes phút)',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.exercise,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: AppColors.exercise.withValues(alpha: 0.14),
                    valueColor: const AlwaysStoppedAnimation(AppColors.exercise),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bài tập hướng dẫn', style: AppTextStyles.headlineSmall),
                    const SizedBox(height: 2),
                    Text(
                      'Tập theo đồng hồ đếm giờ · Tự động ghi nhận khi hoàn thành',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'Tất cả',
                  selected: _selectedIntensity == 'all',
                  onTap: () => setState(() => _selectedIntensity = 'all'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Nhẹ (5 phút)',
                  selected: _selectedIntensity == 'low',
                  onTap: () => setState(() => _selectedIntensity = 'low'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Trung bình (7-8 phút)',
                  selected: _selectedIntensity == 'medium',
                  onTap: () => setState(() => _selectedIntensity = 'medium'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Cao (HIIT)',
                  selected: _selectedIntensity == 'high',
                  onTap: () => setState(() => _selectedIntensity = 'high'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          ..._filteredWorkouts.map(
            (workout) => _GuidedWorkoutCard(
              workout: workout,
              onStart: () => _openGuidedWorkout(workout),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: Text('Đã hoàn thành hôm nay', style: AppTextStyles.headlineSmall),
              ),
              TextButton.icon(
                onPressed: () => context.push('/home/exercise/add'),
                icon: const Icon(Icons.edit_note_rounded, size: 18),
                label: const Text('Ghi thủ công'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (exercise.exercises.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.directions_run_rounded,
                    size: 44,
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Chưa có bài tập nào hôm nay',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chọn một bài tập hướng dẫn ở trên để bắt đầu tập ngay, hệ thống sẽ tự lưu giúp bạn!',
                    style: AppTextStyles.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...exercise.exercises.map((e) {
              final isGuided =
                  (e.notes ?? '').contains('Tập theo hướng dẫn');
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
                  boxShadow: AppColors.softShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.exercise.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isGuided
                            ? Icons.verified_rounded
                            : Icons.directions_run_rounded,
                        color: AppColors.exercise,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.name, style: AppTextStyles.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            '${e.durationMinutes} phút · ${e.caloriesBurned ?? 0} kcal',
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          if (e.notes != null && e.notes!.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              e.notes!,
                              style: AppTextStyles.bodySmall.copyWith(
                                fontSize: 11,
                                color: isGuided
                                    ? AppColors.primary
                                    : AppColors.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                        size: 20,
                      ),
                      onPressed: () =>
                          context.read<ExerciseViewModel>().deleteExercise(e.id),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value, unit;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTextStyles.headlineLarge.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 4),
              Text(unit, style: AppTextStyles.bodySmall),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.labelMedium),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: selected ? Colors.white : AppColors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _GuidedWorkoutCard extends StatelessWidget {
  final GuidedWorkout workout;
  final VoidCallback onStart;

  const _GuidedWorkoutCard({
    required this.workout,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
        boxShadow: AppColors.softShadow,
      ),
      child: InkWell(
        onTap: onStart,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: workout.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(workout.icon, color: workout.color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.name,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      workout.subtitle,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _MiniTag(
                          icon: Icons.timer_outlined,
                          text: '${workout.totalMinutes} phút',
                          color: workout.color,
                        ),
                        _MiniTag(
                          icon: Icons.local_fire_department_outlined,
                          text: '~${workout.estimatedCalories} kcal',
                          color: AppColors.nutrition,
                        ),
                        _MiniTag(
                          icon: Icons.fitness_center_rounded,
                          text: '${workout.exerciseStepCount} động tác',
                          color: AppColors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: workout.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
                    SizedBox(width: 2),
                    Text(
                      'Tập',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _MiniTag({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 3),
        Text(
          text,
          style: AppTextStyles.bodySmall.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
