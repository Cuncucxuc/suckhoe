import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/exercise_model.dart';
import '../../../models/guided_workout_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/exercise_viewmodel.dart';
import '../../../viewmodels/health_profile_viewmodel.dart';

enum _WorkoutPhase { overview, running, completed }

class GuidedWorkoutScreen extends StatefulWidget {
  final GuidedWorkout workout;

  const GuidedWorkoutScreen({
    super.key,
    required this.workout,
  });

  @override
  State<GuidedWorkoutScreen> createState() => _GuidedWorkoutScreenState();
}

class _GuidedWorkoutScreenState extends State<GuidedWorkoutScreen> {
  _WorkoutPhase _phase = _WorkoutPhase.overview;
  int _currentStepIndex = 0;
  int _remainingSeconds = 0;
  int _trackedActiveSeconds = 0;
  int _trackedTotalSeconds = 0;
  bool _isPaused = false;
  bool _isSaving = false;
  bool _savedAutoRecord = false;
  int _loggedMinutes = 0;
  int _loggedCalories = 0;
  int _completionPercent = 0;
  Timer? _timer;

  GuidedWorkout get _workout => widget.workout;
  WorkoutStep get _currentStep => _workout.steps[_currentStepIndex];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startWorkout() {
    setState(() {
      _phase = _WorkoutPhase.running;
      _currentStepIndex = 0;
      _remainingSeconds = _workout.steps.first.durationSeconds;
      _trackedActiveSeconds = 0;
      _trackedTotalSeconds = 0;
      _isPaused = false;
    });
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_isPaused) return;

      setState(() {
        _trackedTotalSeconds++;
        if (!_currentStep.isRest) {
          _trackedActiveSeconds++;
        }
        if (_remainingSeconds > 1) {
          _remainingSeconds--;
        } else {
          _advanceStep();
        }
      });
    });
  }

  void _advanceStep() {
    if (_currentStepIndex + 1 < _workout.steps.length) {
      _currentStepIndex++;
      _remainingSeconds = _workout.steps[_currentStepIndex].durationSeconds;
    } else {
      _finishWorkout();
    }
  }

  void _togglePause() {
    setState(() => _isPaused = !_isPaused);
  }

  void _skipStep() {
    setState(() {
      _advanceStep();
    });
  }

  Future<void> _confirmStopEarly() async {
    final wasPaused = _isPaused;
    setState(() => _isPaused = true);

    final canSave = _trackedTotalSeconds >= 5;
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kết thúc buổi tập?'),
        content: Text(
          canSave
              ? 'Bạn đã tập thực tế ${_formatTime(_trackedTotalSeconds)}. Bạn muốn lưu kết quả này hay thoát không lưu?'
              : 'Bạn mới bắt đầu (${_formatTime(_trackedTotalSeconds)}). Bạn có muốn thoát buổi tập này?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'resume'),
            child: const Text('Tập tiếp'),
          ),
          if (canSave)
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, 'save'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Lưu & Kết thúc'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'discard'),
            child: const Text('Thoát không lưu', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (action == 'save') {
      await _finishWorkout();
    } else if (action == 'discard') {
      _timer?.cancel();
      Navigator.of(context).pop();
    } else {
      setState(() => _isPaused = wasPaused);
    }
  }

  Future<void> _finishWorkout() async {
    _timer?.cancel();

    final totalActiveTarget = _workout.activeSeconds.clamp(1, 999999);
    final ratio = (_trackedActiveSeconds / totalActiveTarget).clamp(0.0, 1.0);
    final pct = (ratio * 100).round();
    final mins = (_trackedTotalSeconds / 60).ceil().clamp(1, 180);
    final cals = (_workout.estimatedCalories * ratio).round().clamp(5, 1000);

    setState(() {
      _phase = _WorkoutPhase.completed;
      _isSaving = true;
      _loggedMinutes = mins;
      _loggedCalories = cals;
      _completionPercent = pct;
    });

    final userId = context.read<AuthViewModel>().user?.uid;
    if (userId == null) {
      if (mounted) setState(() => _isSaving = false);
      return;
    }
    final profileId =
        context.read<HealthProfileViewModel>().selectedProfile?.id ?? '';

    await context.read<ExerciseViewModel>().addExercise(
          ExerciseModel(
            id: '',
            profileId: profileId,
            userId: userId,
            name: _workout.name,
            category: _workout.category,
            durationMinutes: mins,
            caloriesBurned: cals,
            intensity: _workout.intensity,
            notes: 'Tập theo hướng dẫn · Hoàn thành $pct% (${_formatTime(_trackedTotalSeconds)})',
            exercisedAt: DateTime.now(),
            createdAt: DateTime.now(),
          ),
        );
    _savedAutoRecord = true;

    if (mounted) {
      setState(() => _isSaving = false);
    }
  }

  String _formatTime(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _phase != _WorkoutPhase.running,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _phase == _WorkoutPhase.running) {
          _confirmStopEarly();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(_workout.name),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (_phase == _WorkoutPhase.running) {
                _confirmStopEarly();
              } else {
                Navigator.of(context).pop();
              }
            },
          ),
        ),
        body: switch (_phase) {
          _WorkoutPhase.overview => _buildOverview(),
          _WorkoutPhase.running => _buildRunning(),
          _WorkoutPhase.completed => _buildCompleted(),
        },
      ),
    );
  }

  Widget _buildOverview() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _workout.color,
                      _workout.color.withValues(alpha: 0.78),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: AppColors.coloredShadow(_workout.color),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(_workout.icon, color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _workout.name,
                                style: AppTextStyles.headlineSmall.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _workout.subtitle,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _OverviewChip(
                          icon: Icons.timer_outlined,
                          text: '${_workout.totalMinutes} phút',
                        ),
                        _OverviewChip(
                          icon: Icons.local_fire_department_outlined,
                          text: '~${_workout.estimatedCalories} kcal',
                        ),
                        _OverviewChip(
                          icon: Icons.speed_rounded,
                          text: 'Mức ${_workout.intensityLabel}',
                        ),
                        _OverviewChip(
                          icon: Icons.format_list_numbered_rounded,
                          text: '${_workout.exerciseStepCount} động tác',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('Lộ trình bài tập', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 10),
              ..._workout.steps.asMap().entries.map((entry) {
                final step = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: step.isRest
                        ? AppColors.surfaceVariant.withValues(alpha: 0.7)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.divider.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: (step.isRest ? AppColors.water : _workout.color)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          step.icon,
                          size: 20,
                          color: step.isRest ? AppColors.water : _workout.color,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.title,
                              style: AppTextStyles.titleMedium.copyWith(
                                color: step.isRest
                                    ? AppColors.onSurfaceVariant
                                    : AppColors.onSurface,
                              ),
                            ),
                            Text(
                              step.instruction,
                              style: AppTextStyles.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${step.durationSeconds}s',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: step.isRest ? AppColors.water : _workout.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _startWorkout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _workout.color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 26),
                label: const Text(
                  'Bắt đầu tập ngay',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRunning() {
    final step = _currentStep;
    final stepColor = step.isRest ? AppColors.water : _workout.color;
    final stepProgress = 1 - (_remainingSeconds / step.durationSeconds).clamp(0.0, 1.0);
    final overallProgress =
        (_currentStepIndex + stepProgress) / _workout.steps.length;
    final nextStep = _currentStepIndex + 1 < _workout.steps.length
        ? _workout.steps[_currentStepIndex + 1]
        : null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Bước ${_currentStepIndex + 1} / ${_workout.steps.length}',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Đã tập: ${_formatTime(_trackedTotalSeconds)}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: overallProgress.clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: stepColor.withValues(alpha: 0.14),
                valueColor: AlwaysStoppedAnimation(stepColor),
              ),
            ),
            const Spacer(),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: stepColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                step.isRest ? 'THỜI GIAN NGHỈ' : 'ĐANG THỰC HIỆN',
                style: AppTextStyles.labelMedium.copyWith(
                  color: stepColor,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: 210,
              height: 210,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 210,
                    height: 210,
                    child: CircularProgressIndicator(
                      value: (_remainingSeconds / step.durationSeconds).clamp(0.0, 1.0),
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      backgroundColor: stepColor.withValues(alpha: 0.14),
                      valueColor: AlwaysStoppedAnimation(stepColor),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(step.icon, size: 32, color: stepColor),
                      const SizedBox(height: 4),
                      Text(
                        _formatTime(_remainingSeconds),
                        style: AppTextStyles.displayLarge.copyWith(
                          color: AppColors.onSurface,
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (_isPaused)
                        Text(
                          'Đã tạm dừng',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Text(
              step.title,
              style: AppTextStyles.headlineMedium.copyWith(
                color: AppColors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
              ),
              child: Text(
                step.instruction,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.onSurfaceVariant,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),

            if (nextStep != null)
              Text(
                'Tiếp theo: ${nextStep.title} (${nextStep.durationSeconds}s)',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const Spacer(),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _confirmStopEarly,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: BorderSide(color: AppColors.error.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.stop_rounded, size: 20),
                    label: const Text('Kết thúc'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _togglePause,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: stepColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: Icon(
                      _isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                      size: 22,
                    ),
                    label: Text(
                      _isPaused ? 'Tiếp tục' : 'Tạm dừng',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  onPressed: _skipStep,
                  tooltip: 'Bỏ qua bước này',
                  icon: const Icon(Icons.skip_next_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompleted() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.successLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                size: 48,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Hoàn thành buổi tập!',
              style: AppTextStyles.headlineLarge.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isSaving
                  ? 'Đang tự động lưu kết quả buổi tập...'
                  : _savedAutoRecord
                      ? 'Kết quả đã được tự động ghi nhận vào nhật ký luyện tập hôm nay.'
                      : 'Cảm ơn bạn đã vận động hôm nay!',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _ResultStatBox(
                    icon: Icons.timer_rounded,
                    color: AppColors.exercise,
                    value: '$_loggedMinutes phút',
                    label: 'Thời gian',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResultStatBox(
                    icon: Icons.local_fire_department_rounded,
                    color: AppColors.nutrition,
                    value: '$_loggedCalories kcal',
                    label: 'Tiêu hao',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResultStatBox(
                    icon: Icons.check_circle_rounded,
                    color: AppColors.primary,
                    value: '$_completionPercent%',
                    label: 'Hoàn thành',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Quay lại Luyện tập',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _OverviewChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultStatBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _ResultStatBox({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
