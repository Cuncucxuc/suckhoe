import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/reminder_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/reminder_viewmodel.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});
  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _type = 'custom';
  String _time = '08:00';
  final List<int> _repeatDays = [];
  bool _isLoading = false;

  final List<Map<String, dynamic>> _types = [
    {'value': 'medicine', 'label': 'Uống thuốc', 'icon': Icons.medication_rounded, 'color': AppColors.error},
    {'value': 'water', 'label': 'Uống nước', 'icon': Icons.water_drop_rounded, 'color': AppColors.water},
    {'value': 'exercise', 'label': 'Luyện tập', 'icon': Icons.directions_run_rounded, 'color': AppColors.exercise},
    {'value': 'checkup', 'label': 'Tái khám', 'icon': Icons.local_hospital_rounded, 'color': AppColors.info},
    {'value': 'custom', 'label': 'Khác', 'icon': Icons.alarm_rounded, 'color': AppColors.mood},
  ];

  final List<String> _days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _pickTime() async {
    final parts = _time.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
    );
    if (picked != null) {
      setState(() => _time = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final userId = context.read<AuthViewModel>().user?.uid ?? '';
    final reminder = ReminderModel(
      id: '',
      userId: userId,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.isNotEmpty ? _descCtrl.text : null,
      type: _type,
      time: _time,
      repeatDays: _repeatDays,
      createdAt: DateTime.now(),
    );
    await context.read<ReminderViewModel>().addReminder(reminder);
    if (mounted) {
      setState(() => _isLoading = false);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Tạo nhắc nhở')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'Tiêu đề nhắc nhở *', hintText: 'VD: Uống thuốc huyết áp', prefixIcon: Icon(Icons.alarm_outlined)),
                    validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập tiêu đề' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descCtrl,
                    decoration: const InputDecoration(labelText: 'Ghi chú thêm', hintText: 'VD: Uống 1 viên sau ăn', prefixIcon: Icon(Icons.notes_outlined)),
                  ),
                  const SizedBox(height: 20),
                  Text('Loại nhắc nhở', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _types.map((t) => ChoiceChip(
                      avatar: Icon(t['icon'] as IconData, size: 16, color: _type == t['value'] ? t['color'] as Color : null),
                      label: Text(t['label'] as String),
                      selected: _type == t['value'],
                      onSelected: (_) => setState(() => _type = t['value'] as String),
                      selectedColor: (t['color'] as Color).withValues(alpha: 0.15),
                    )).toList(),
                  ),
                  const SizedBox(height: 20),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.access_time_rounded, color: AppColors.primary),
                    title: Text('Giờ nhắc nhở: $_time', style: AppTextStyles.titleMedium),
                    trailing: TextButton(onPressed: _pickTime, child: const Text('Chọn giờ')),
                  ),
                  const SizedBox(height: 8),
                  Text('Lặp lại các ngày (bỏ trống nếu chỉ 1 lần)', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: List.generate(7, (i) => FilterChip(
                      label: Text(_days[i]),
                      selected: _repeatDays.contains(i),
                      onSelected: (v) => setState(() => v ? _repeatDays.add(i) : _repeatDays.remove(i)),
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : const Text('Lưu nhắc nhở'),
            ),
          ],
        ),
      ),
    );
  }
}
