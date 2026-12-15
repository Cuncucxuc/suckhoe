import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/reminder_viewmodel.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});
  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthViewModel>().user?.uid;
      if (userId != null) context.read<ReminderViewModel>().loadReminders(userId);
    });
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'medicine': return Icons.medication_rounded;
      case 'water': return Icons.water_drop_rounded;
      case 'exercise': return Icons.directions_run_rounded;
      case 'checkup': return Icons.local_hospital_rounded;
      default: return Icons.alarm_rounded;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'medicine': return AppColors.error;
      case 'water': return AppColors.water;
      case 'exercise': return AppColors.exercise;
      case 'checkup': return AppColors.info;
      default: return AppColors.mood;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reminders = context.watch<ReminderViewModel>().reminders;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Nhắc nhở sức khỏe'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/home/reminders/add'),
          ),
        ],
      ),
      body: reminders.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.alarm_outlined, size: 64, color: AppColors.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('Chưa có nhắc nhở nào', style: AppTextStyles.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Tạo nhắc nhở uống thuốc, uống nước, tập thể dục...', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Tạo nhắc nhở'),
                    onPressed: () => context.push('/home/reminders/add'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reminders.length,
              itemBuilder: (_, i) {
                final r = reminders[i];
                final color = _getTypeColor(r.type);
                final desc = r.description != null && r.description!.isNotEmpty ? ' · ${r.description}' : '';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: Icon(_getTypeIcon(r.type), color: color),
                    ),
                    title: Text(r.title, style: AppTextStyles.titleMedium),
                    subtitle: Text('${r.time}$desc', style: AppTextStyles.bodySmall),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: r.isEnabled,
                          onChanged: (_) => context.read<ReminderViewModel>().toggleReminder(r),
                          activeThumbColor: AppColors.primary,
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
                          onPressed: () => context.read<ReminderViewModel>().deleteReminder(r.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: reminders.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => context.push('/home/reminders/add'),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add_rounded, color: Colors.white),
            )
          : null,
    );
  }
}
