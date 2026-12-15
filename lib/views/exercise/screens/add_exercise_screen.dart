import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/exercise_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/health_profile_viewmodel.dart';
import '../../../viewmodels/exercise_viewmodel.dart';

class AddExerciseScreen extends StatefulWidget {
  const AddExerciseScreen({super.key});
  @override
  State<AddExerciseScreen> createState() => _AddExerciseScreenState();
}

class _AddExerciseScreenState extends State<AddExerciseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _caloriesCtrl = TextEditingController();
  String _category = 'cardio';
  String _intensity = 'medium';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _categories = [
    {'value': 'cardio', 'label': 'Cardio', 'icon': Icons.directions_run_rounded},
    {'value': 'strength', 'label': 'Sức mạnh / Gym', 'icon': Icons.fitness_center_rounded},
    {'value': 'flexibility', 'label': 'Yoga / Giãn cơ', 'icon': Icons.self_improvement_rounded},
    {'value': 'sports', 'label': 'Thể thao', 'icon': Icons.sports_soccer_rounded},
    {'value': 'other', 'label': 'Khác', 'icon': Icons.more_horiz_rounded},
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _durationCtrl.dispose();
    _caloriesCtrl.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final userId = context.read<AuthViewModel>().user?.uid ?? '';
    final profileId = context.read<HealthProfileViewModel>().selectedProfile?.id ?? '';
    final exercise = ExerciseModel(
      id: '',
      profileId: profileId,
      userId: userId,
      name: _nameCtrl.text.trim(),
      category: _category,
      durationMinutes: int.parse(_durationCtrl.text),
      caloriesBurned: _caloriesCtrl.text.isNotEmpty ? int.tryParse(_caloriesCtrl.text) : null,
      intensity: _intensity,
      exercisedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );
    await context.read<ExerciseViewModel>().addExercise(exercise);
    if (mounted) {
      setState(() => _isLoading = false);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Thêm bài tập')),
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
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Tên bài tập', hintText: 'VD: Chạy bộ ngoài trời', prefixIcon: Icon(Icons.fitness_center_outlined)),
                    validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập tên bài tập' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _durationCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Thời lượng (phút)', hintText: '30', prefixIcon: Icon(Icons.timer_outlined)),
                    validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập thời gian' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _caloriesCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Calo ước tính tiêu thụ (kcal)', hintText: '180', prefixIcon: Icon(Icons.local_fire_department_outlined)),
                  ),
                  const SizedBox(height: 20),
                  Text('Loại bài tập', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((c) => ChoiceChip(
                      label: Text(c['label']),
                      selected: _category == c['value'],
                      onSelected: (_) => setState(() => _category = c['value']),
                      selectedColor: AppColors.exercise.withValues(alpha: 0.15),
                    )).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text('Cường độ', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(label: const Text('Nhẹ'), selected: _intensity == 'low', onSelected: (_) => setState(() => _intensity = 'low'), selectedColor: AppColors.success.withValues(alpha: 0.15)),
                      ChoiceChip(label: const Text('Vừa'), selected: _intensity == 'medium', onSelected: (_) => setState(() => _intensity = 'medium'), selectedColor: AppColors.warning.withValues(alpha: 0.15)),
                      ChoiceChip(label: const Text('Cao'), selected: _intensity == 'high', onSelected: (_) => setState(() => _intensity = 'high'), selectedColor: AppColors.error.withValues(alpha: 0.15)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : const Text('Lưu bài tập'),
            ),
          ],
        ),
      ),
    );
  }
}
