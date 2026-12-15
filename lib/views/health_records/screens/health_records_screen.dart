import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/health_record_viewmodel.dart';

class HealthRecordsScreen extends StatefulWidget {
  const HealthRecordsScreen({super.key});
  @override
  State<HealthRecordsScreen> createState() => _HealthRecordsScreenState();
}

class _HealthRecordsScreenState extends State<HealthRecordsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthViewModel>().user?.uid;
      if (userId != null) context.read<HealthRecordViewModel>().loadRecords(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final records = context.watch<HealthRecordViewModel>().records;
    final isLoading = context.watch<HealthRecordViewModel>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Chỉ số sức khỏe'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 20),
              ),
              onPressed: () => context.push('/home/records/add'),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : records.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.monitor_heart_outlined, size: 42, color: AppColors.primary),
                        ),
                        const SizedBox(height: 18),
                        Text('Chưa có chỉ số nào', style: AppTextStyles.headlineSmall),
                        const SizedBox(height: 8),
                        Text(
                          'Ghi lại các chỉ số cân nặng, huyết áp, nhịp tim để theo dõi sức khỏe mỗi ngày.',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: 220,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.add_rounded, size: 20),
                            label: const Text('Thêm chỉ số đầu tiên'),
                            onPressed: () => context.push('/home/records/add'),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: records.length,
                  itemBuilder: (_, i) {
                    final r = records[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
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
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.access_time_rounded, size: 14, color: AppColors.onSurfaceVariant),
                                    const SizedBox(width: 5),
                                    Text(
                                      DateFormat('dd/MM/yyyy · HH:mm').format(r.recordedAt),
                                      style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 19, color: AppColors.error),
                                onPressed: () => context.read<HealthRecordViewModel>().deleteRecord(r.id),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (r.weight != null)
                                _Metric(
                                  label: 'Cân nặng',
                                  value: '${r.weight!.toStringAsFixed(1)} kg',
                                  color: AppColors.primary,
                                ),
                              if (r.height != null)
                                _Metric(
                                  label: 'Chiều cao',
                                  value: '${r.height!.toStringAsFixed(0)} cm',
                                  color: AppColors.secondary,
                                ),
                              if (r.systolicBP != null)
                                _Metric(
                                  label: 'Huyết áp',
                                  value: '${r.systolicBP}/${r.diastolicBP ?? '-'} mmHg',
                                  color: AppColors.bloodPressure,
                                ),
                              if (r.heartRate != null)
                                _Metric(
                                  label: 'Nhịp tim',
                                  value: '${r.heartRate} bpm',
                                  color: AppColors.heartRate,
                                ),
                              if (r.bloodSugar != null)
                                _Metric(
                                  label: 'Đường huyết',
                                  value: '${r.bloodSugar!.toStringAsFixed(1)} mmol/L',
                                  color: AppColors.warning,
                                ),
                              if (r.temperature != null)
                                _Metric(
                                  label: 'Nhiệt độ',
                                  value: '${r.temperature!.toStringAsFixed(1)} °C',
                                  color: AppColors.accent,
                                ),
                              if (r.oxygenSaturation != null)
                                _Metric(
                                  label: 'SpO2',
                                  value: '${r.oxygenSaturation!.toStringAsFixed(0)}%',
                                  color: AppColors.info,
                                ),
                            ],
                          ),
                          if (r.notes != null && r.notes!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                r.notes!,
                                style: AppTextStyles.bodySmall.copyWith(color: AppColors.onSurfaceVariant),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: records.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => context.push('/home/records/add'),
              backgroundColor: AppColors.primary,
              elevation: 4,
              child: const Icon(Icons.add_rounded, color: Colors.white),
            )
          : null,
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Metric({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}
