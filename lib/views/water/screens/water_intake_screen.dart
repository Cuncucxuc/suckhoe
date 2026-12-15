import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/water_intake_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/health_profile_viewmodel.dart';
import '../../../viewmodels/water_intake_viewmodel.dart';

class WaterIntakeScreen extends StatefulWidget {
  const WaterIntakeScreen({super.key});
  @override
  State<WaterIntakeScreen> createState() => _WaterIntakeScreenState();
}

class _WaterIntakeScreenState extends State<WaterIntakeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthViewModel>().user?.uid;
      final weight = context.read<HealthProfileViewModel>().selectedProfile?.weight;
      if (userId != null) {
        context.read<WaterIntakeViewModel>().loadEntries(userId, profileWeightKg: weight);
      } else {
        context.read<WaterIntakeViewModel>().initAndSync(weightKg: weight);
      }
    });
  }

  Future<void> _addWater(int ml) async {
    final userId = context.read<AuthViewModel>().user?.uid;
    if (userId == null) return;
    final profileId = context.read<HealthProfileViewModel>().selectedProfile?.id ?? '';
    final entry = WaterIntakeModel(
      id: '',
      profileId: profileId,
      userId: userId,
      amountMl: ml,
      drinkType: 'water',
      loggedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );
    await context.read<WaterIntakeViewModel>().addEntry(entry);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('💧 Đã ghi nhận +$ml ml nước!'),
        backgroundColor: AppColors.water,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pickTime({required bool isStart, required WaterIntakeViewModel water}) async {
    final initialTotal = isStart ? water.startMinutes : water.endMinutes;
    final initial = TimeOfDay(hour: initialTotal ~/ 60, minute: initialTotal % 60);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final pickedMinutes = picked.hour * 60 + picked.minute;
    if (isStart) {
      if (pickedMinutes >= water.endMinutes) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Giờ bắt đầu phải trước giờ kết thúc'),
            backgroundColor: AppColors.warning,
          ),
        );
        return;
      }
      await water.updateReminderSettings(startMinutes: pickedMinutes);
    } else {
      if (pickedMinutes <= water.startMinutes) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Giờ kết thúc phải sau giờ bắt đầu'),
            backgroundColor: AppColors.warning,
          ),
        );
        return;
      }
      await water.updateReminderSettings(endMinutes: pickedMinutes);
    }
  }

  void _showEditGoalDialog(WaterIntakeViewModel water) {
    final ctrl = TextEditingController(text: '${water.dailyGoalMl}');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Mục tiêu uống nước/ngày'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (water.profileWeightKg != null && water.profileWeightKg! > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Theo cân nặng ${water.profileWeightKg!.toStringAsFixed(0)} kg, mức khuyến nghị là ${water.recommendedGoalFromWeight} ml/ngày.',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.water),
                ),
              ),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Mục tiêu (ml)',
                hintText: 'VD: 2200',
                suffixText: 'ml',
              ),
            ),
          ],
        ),
        actions: [
          if (water.isCustomGoal)
            TextButton(
              onPressed: () {
                water.resetGoalToRecommended();
                Navigator.pop(context);
              },
              child: const Text('Dùng gợi ý'),
            ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(90, 42),
              backgroundColor: AppColors.water,
            ),
            onPressed: () {
              final val = int.tryParse(ctrl.text.trim());
              if (val != null && val >= 500) {
                water.setDailyGoal(val, isCustom: true);
              }
              Navigator.pop(context);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  String _formatMinutes(int totalMinutes) {
    final h = (totalMinutes ~/ 60).toString().padLeft(2, '0');
    final m = (totalMinutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatNextReminderText(WaterIntakeViewModel water) {
    if (!water.reminderEnabled) return 'Đang tắt nhắc nhở tự động';
    final next = water.nextReminderTime;
    if (next == null) return 'Chưa có lịch nhắc hợp lệ';
    final now = DateTime.now();
    final hhmm = '${next.hour.toString().padLeft(2, '0')}:${next.minute.toString().padLeft(2, '0')}';
    final diffMin = next.difference(now).inMinutes;
    if (next.day != now.day) {
      return 'Lần nhắc tiếp theo: ngày mai lúc $hhmm';
    }
    if (diffMin <= 0) {
      return 'Đang đến giờ uống nước ($hhmm)';
    }
    if (diffMin < 60) {
      return 'Lần nhắc tiếp theo: $hhmm (sau $diffMin phút)';
    }
    final hours = diffMin ~/ 60;
    final mins = diffMin % 60;
    return mins > 0
        ? 'Lần nhắc tiếp theo: $hhmm (sau ${hours}g ${mins}p)'
        : 'Lần nhắc tiếp theo: $hhmm (sau $hours giờ)';
  }

  @override
  Widget build(BuildContext context) {
    final water = context.watch<WaterIntakeViewModel>();
    final slots = water.todayScheduleSlots;
    final nextSlot = water.nextReminderTime;
    final remainingMl = (water.dailyGoalMl - water.totalMlToday).clamp(0, water.dailyGoalMl);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Nhắc nhở & Uống nước')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (water.activeReminderPrompt) ...[
            _ActiveReminderBanner(
              cupMl: water.cupMl,
              onDrinkNow: () => _addWater(water.cupMl),
              onSnooze: () => water.snoozeReminder(minutes: 15),
              onDismiss: () => water.dismissReminderPrompt(),
            ),
            const SizedBox(height: 16),
          ],

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: water.reminderEnabled
                    ? AppColors.water.withValues(alpha: 0.45)
                    : AppColors.divider.withValues(alpha: 0.6),
              ),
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
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0284C7), Color(0xFF38BDF8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Nhắc uống nước tự động', style: AppTextStyles.titleLarge),
                          const SizedBox(height: 2),
                          Text(
                            _formatNextReminderText(water),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: water.reminderEnabled ? AppColors.water : AppColors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: water.reminderEnabled,
                      activeThumbColor: AppColors.water,
                      activeTrackColor: AppColors.water.withValues(alpha: 0.35),
                      onChanged: (v) => water.updateReminderSettings(enabled: v),
                    ),
                  ],
                ),
                if (water.reminderEnabled) ...[
                  const SizedBox(height: 14),
                  Text('Khung giờ nhắc trong ngày', style: AppTextStyles.labelMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _TimePickerTile(
                          label: 'Bắt đầu',
                          time: _formatMinutes(water.startMinutes),
                          onTap: () => _pickTime(isStart: true, water: water),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _TimePickerTile(
                          label: 'Kết thúc',
                          time: _formatMinutes(water.endMinutes),
                          onTap: () => _pickTime(isStart: false, water: water),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('Tần suất nhắc', style: AppTextStyles.labelMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      (60, 'Mỗi 1 giờ'),
                      (90, 'Mỗi 1.5 giờ'),
                      (120, 'Mỗi 2 giờ'),
                      (180, 'Mỗi 3 giờ'),
                    ].map((opt) {
                      final selected = water.intervalMinutes == opt.$1;
                      return ChoiceChip(
                        label: Text(opt.$2),
                        selected: selected,
                        selectedColor: AppColors.water.withValues(alpha: 0.16),
                        labelStyle: AppTextStyles.bodySmall.copyWith(
                          color: selected ? AppColors.water : AppColors.onSurface,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                        side: BorderSide(
                          color: selected ? AppColors.water : AppColors.divider,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        onSelected: (_) => water.updateReminderSettings(intervalMinutes: opt.$1),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => water.triggerTestReminder(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 44),
                        foregroundColor: AppColors.water,
                        side: BorderSide(color: AppColors.water.withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.notifications_outlined, size: 18),
                      label: const Text('Thử thông báo nhắc uống nước'),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
              boxShadow: AppColors.softShadow,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 108,
                      height: 108,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 100,
                            height: 100,
                            child: CircularProgressIndicator(
                              value: water.progressPercent,
                              strokeWidth: 10,
                              backgroundColor: AppColors.water.withValues(alpha: 0.12),
                              color: AppColors.water,
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${(water.progressPercent * 100).round()}%',
                                style: AppTextStyles.headlineMedium.copyWith(color: AppColors.water),
                              ),
                              Text('${water.totalMlToday} ml', style: AppTextStyles.bodySmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Mục tiêu: ${water.dailyGoalMl} ml',
                                  style: AppTextStyles.titleLarge,
                                ),
                              ),
                              InkWell(
                                onTap: () => _showEditGoalDialog(water),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Text(
                                    'Sửa',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.water,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            remainingMl > 0
                                ? 'Còn thiếu $remainingMl ml để đạt mục tiêu hôm nay'
                                : '🎉 Tuyệt vời! Bạn đã uống đủ nước hôm nay.',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: remainingMl > 0 ? AppColors.onSurfaceVariant : AppColors.success,
                              fontWeight: remainingMl > 0 ? FontWeight.w400 : FontWeight.w600,
                            ),
                          ),
                          if (water.profileWeightKg != null && water.profileWeightKg! > 0) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Gợi ý theo cân nặng (${water.profileWeightKg!.toStringAsFixed(0)} kg): ${water.recommendedGoalFromWeight} ml',
                              style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0284C7), Color(0xFF0EA5E9)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: AppColors.coloredShadow(AppColors.water),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => _addWater(water.cupMl),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    icon: const Icon(Icons.water_drop_rounded, size: 20),
                    label: Text('Tôi vừa uống 1 ly (+${water.cupMl} ml)'),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [150, 200, 300, 500].map((ml) {
                    return ActionChip(
                      label: Text('+$ml ml', style: AppTextStyles.bodySmall.copyWith(color: AppColors.water, fontWeight: FontWeight.w600)),
                      onPressed: () => _addWater(ml),
                      backgroundColor: AppColors.surfaceVariant.withValues(alpha: 0.7),
                      side: BorderSide(color: AppColors.water.withValues(alpha: 0.3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          if (water.reminderEnabled && slots.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text('Lịch nhắc hôm nay (${slots.length} mốc)', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
                boxShadow: AppColors.softShadow,
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: slots.map((slot) {
                  final completed = water.isSlotCompleted(slot);
                  final isNext = nextSlot != null &&
                      nextSlot.year == slot.year &&
                      nextSlot.month == slot.month &&
                      nextSlot.day == slot.day &&
                      nextSlot.hour == slot.hour &&
                      nextSlot.minute == slot.minute;
                  final passed = slot.isBefore(DateTime.now()) && !completed;
                  final timeStr =
                      '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}';

                  Color bg;
                  Color fg;
                  Color border;
                  IconData icon;

                  if (completed) {
                    bg = AppColors.successLight;
                    fg = AppColors.success;
                    border = AppColors.success.withValues(alpha: 0.35);
                    icon = Icons.check_circle_rounded;
                  } else if (isNext) {
                    bg = AppColors.infoLight;
                    fg = AppColors.water;
                    border = AppColors.water;
                    icon = Icons.notifications_active_rounded;
                  } else if (passed) {
                    bg = AppColors.surfaceVariant;
                    fg = AppColors.onSurfaceVariant;
                    border = AppColors.divider;
                    icon = Icons.schedule_rounded;
                  } else {
                    bg = AppColors.surface;
                    fg = AppColors.onSurface;
                    border = AppColors.divider;
                    icon = Icons.alarm_rounded;
                  }

                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border, width: isNext ? 1.5 : 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 15, color: fg),
                        const SizedBox(width: 5),
                        Text(
                          isNext ? '$timeStr · Tiếp theo' : timeStr,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: fg,
                            fontWeight: (completed || isNext) ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: 22),
          Text('Lịch sử uống nước hôm nay', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 10),
          if (water.entries.isEmpty)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
              ),
              alignment: Alignment.center,
              child: Text(
                'Chưa có ly nước nào được ghi nhận hôm nay',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
              ),
            )
          else
            ...water.entries.map((e) {
              final timeStr =
                  '${e.loggedAt.hour.toString().padLeft(2, '0')}:${e.loggedAt.minute.toString().padLeft(2, '0')}';
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
                  boxShadow: AppColors.softShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.water.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(Icons.water_drop_rounded, color: AppColors.water, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text('${e.amountMl} ml', style: AppTextStyles.titleMedium)),
                    Text(timeStr, style: AppTextStyles.bodySmall),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
                      onPressed: () => context.read<WaterIntakeViewModel>().deleteEntry(e.id),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ActiveReminderBanner extends StatelessWidget {
  final int cupMl;
  final VoidCallback onDrinkNow;
  final VoidCallback onSnooze;
  final VoidCallback onDismiss;

  const _ActiveReminderBanner({
    required this.cupMl,
    required this.onDrinkNow,
    required this.onSnooze,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0369A1), Color(0xFF0EA5E9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppColors.coloredShadow(AppColors.water),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.water_drop_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '💧 Đến giờ uống nước rồi!',
                  style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
                onPressed: onDismiss,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Hãy uống ngay 1 ly $cupMl ml để bù nước và giữ tinh thần tỉnh táo.',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withValues(alpha: 0.92)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onDrinkNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF0369A1),
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Đã uống (+$cupMl ml)'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: onSnooze,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.6)),
                  minimumSize: const Size(0, 44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('15p nữa'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimePickerTile extends StatelessWidget {
  final String label;
  final String time;
  final VoidCallback onTap;

  const _TimePickerTile({
    required this.label,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time_rounded, size: 18, color: AppColors.water),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
                Text(time, style: AppTextStyles.titleMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
