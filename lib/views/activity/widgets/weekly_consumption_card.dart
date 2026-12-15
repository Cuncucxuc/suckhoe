import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/weekly_stats_viewmodel.dart';

enum _WeeklyMetric { caloriesIn, water, caloriesOut }

class WeeklyConsumptionCard extends StatefulWidget {
  final String? targetUserId;

  const WeeklyConsumptionCard({super.key, this.targetUserId});

  @override
  State<WeeklyConsumptionCard> createState() => _WeeklyConsumptionCardState();
}

class _WeeklyConsumptionCardState extends State<WeeklyConsumptionCard> {
  static const List<String> _dayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  static const List<String> _fullDayNames = [
    'Thứ 2',
    'Thứ 3',
    'Thứ 4',
    'Thứ 5',
    'Thứ 6',
    'Thứ 7',
    'Chủ nhật',
  ];

  _WeeklyMetric _metric = _WeeklyMetric.caloriesIn;

  Color get _activeColor {
    switch (_metric) {
      case _WeeklyMetric.caloriesIn:
        return AppColors.nutrition;
      case _WeeklyMetric.water:
        return AppColors.water;
      case _WeeklyMetric.caloriesOut:
        return AppColors.exercise;
    }
  }

  String get _unit {
    switch (_metric) {
      case _WeeklyMetric.caloriesIn:
        return 'kcal';
      case _WeeklyMetric.water:
        return 'ml';
      case _WeeklyMetric.caloriesOut:
        return 'kcal';
    }
  }

  double _valueFor(DailyConsumption day) {
    switch (_metric) {
      case _WeeklyMetric.caloriesIn:
        return day.caloriesIn;
      case _WeeklyMetric.water:
        return day.waterMl.toDouble();
      case _WeeklyMetric.caloriesOut:
        return day.caloriesOut.toDouble();
    }
  }

  double _defaultMaxY() {
    switch (_metric) {
      case _WeeklyMetric.caloriesIn:
        return 2200;
      case _WeeklyMetric.water:
        return 2500;
      case _WeeklyMetric.caloriesOut:
        return 500;
    }
  }

  String _formatTotal(WeeklyStatsViewModel vm) {
    switch (_metric) {
      case _WeeklyMetric.caloriesIn:
        return '${vm.totalCaloriesIn.round()} kcal';
      case _WeeklyMetric.water:
        return '${vm.totalWaterMl} ml';
      case _WeeklyMetric.caloriesOut:
        return '${vm.totalCaloriesOut} kcal';
    }
  }

  String _formatAverage(WeeklyStatsViewModel vm) {
    switch (_metric) {
      case _WeeklyMetric.caloriesIn:
        return '${vm.avgCaloriesIn.round()} kcal/ngày';
      case _WeeklyMetric.water:
        return '${vm.avgWaterMl} ml/ngày';
      case _WeeklyMetric.caloriesOut:
        return '${vm.avgCaloriesOut} kcal/ngày';
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WeeklyStatsViewModel>();
    final userId = widget.targetUserId ?? context.read<AuthViewModel>().user?.uid;
    final days = vm.days;
    final selectedIdx = vm.selectedDayIndex;
    final selectedDay = vm.selectedDay;
    final dateFmt = DateFormat('dd/MM');
    final rangeText = '${dateFmt.format(vm.weekStart)} – ${dateFmt.format(vm.weekEnd)}';

    final maxVal = days.fold<double>(0, (prev, d) => math.max(prev, _valueFor(d)));
    final chartMaxY = math.max(maxVal * 1.25, _defaultMaxY());

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mức tiêu thụ trong tuần', style: AppTextStyles.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      vm.isCurrentWeek ? 'Tuần này · $rangeText' : rangeText,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              _WeekNavButton(
                icon: Icons.chevron_left_rounded,
                onTap: userId == null ? null : () => vm.previousWeek(userId),
              ),
              const SizedBox(width: 6),
              _WeekNavButton(
                icon: Icons.chevron_right_rounded,
                onTap: (userId == null || !vm.canGoNextWeek)
                    ? null
                    : () => vm.nextWeek(userId),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricChip(
                  label: 'Calo nạp',
                  icon: Icons.restaurant_rounded,
                  color: AppColors.nutrition,
                  selected: _metric == _WeeklyMetric.caloriesIn,
                  onTap: () => setState(() => _metric = _WeeklyMetric.caloriesIn),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricChip(
                  label: 'Nước uống',
                  icon: Icons.water_drop_rounded,
                  color: AppColors.water,
                  selected: _metric == _WeeklyMetric.water,
                  onTap: () => setState(() => _metric = _WeeklyMetric.water),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricChip(
                  label: 'Vận động',
                  icon: Icons.local_fire_department_rounded,
                  color: AppColors.exercise,
                  selected: _metric == _WeeklyMetric.caloriesOut,
                  onTap: () => setState(() => _metric = _WeeklyMetric.caloriesOut),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SummaryPill(
                  label: 'Tổng tuần',
                  value: _formatTotal(vm),
                  color: _activeColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryPill(
                  label: 'Trung bình',
                  value: _formatAverage(vm),
                  color: _activeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 170,
            child: vm.isLoading
                ? Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: _activeColor,
                      ),
                    ),
                  )
                : BarChart(
                    BarChartData(
                      maxY: chartMaxY,
                      minY: 0,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: chartMaxY / 4,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: AppColors.divider.withValues(alpha: 0.55),
                          strokeWidth: 1,
                          dashArray: [4, 4],
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchCallback: (event, response) {
                          if (!event.isInterestedForInteractions) return;
                          final spot = response?.spot;
                          if (spot != null) {
                            vm.selectDay(spot.touchedBarGroupIndex);
                          }
                        },
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => AppColors.onSurface,
                          tooltipPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          tooltipMargin: 8,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final val = rod.toY.round();
                            return BarTooltipItem(
                              '${_dayLabels[groupIndex]}: $val $_unit',
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 38,
                            interval: chartMaxY / 2,
                            getTitlesWidget: (value, meta) {
                              if (value == 0) {
                                return Text(
                                  '0',
                                  style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
                                );
                              }
                              final label = value >= 1000
                                  ? '${(value / 1000).toStringAsFixed(1)}k'
                                  : '${value.round()}';
                              return Text(
                                label,
                                style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx > 6) return const SizedBox.shrink();
                              final isSelected = idx == selectedIdx;
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  _dayLabels[idx],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight:
                                        isSelected ? FontWeight.w700 : FontWeight.w500,
                                    color: isSelected
                                        ? _activeColor
                                        : AppColors.onSurfaceVariant,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(7, (i) {
                        final val = _valueFor(days[i]);
                        final isSelected = i == selectedIdx;
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: val,
                              width: 18,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(7),
                              ),
                              color: isSelected
                                  ? _activeColor
                                  : _activeColor.withValues(alpha: 0.32),
                              backDrawRodData: BackgroundBarChartRodData(
                                show: true,
                                toY: chartMaxY,
                                color: AppColors.surfaceVariant,
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 14, color: _activeColor),
                    const SizedBox(width: 6),
                    Text(
                      '${_fullDayNames[selectedIdx]}, ${dateFmt.format(selectedDay.date)}',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _DayStatItem(
                        label: 'Calo nạp',
                        value: '${selectedDay.caloriesIn.round()} kcal',
                        color: AppColors.nutrition,
                      ),
                    ),
                    Expanded(
                      child: _DayStatItem(
                        label: 'Nước uống',
                        value: '${selectedDay.waterMl} ml',
                        color: AppColors.water,
                      ),
                    ),
                    Expanded(
                      child: _DayStatItem(
                        label: 'Vận động',
                        value: '${selectedDay.caloriesOut} kcal',
                        subValue: '${selectedDay.exerciseMinutes} phút',
                        color: AppColors.exercise,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekNavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _WeekNavButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 20,
            color: enabled
                ? AppColors.onSurface
                : AppColors.onSurfaceVariant.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _MetricChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.14) : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.55) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? color : AppColors.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? color : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayStatItem extends StatelessWidget {
  final String label;
  final String value;
  final String? subValue;
  final Color color;

  const _DayStatItem({
    required this.label,
    required this.value,
    required this.color,
    this.subValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
          Text(
            subValue!,
            style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
          ),
      ],
    );
  }
}
