import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/health_calculator.dart';
import '../../../models/health_record_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/health_profile_viewmodel.dart';
import '../../../viewmodels/health_record_viewmodel.dart';

class AddHealthRecordScreen extends StatefulWidget {
  const AddHealthRecordScreen({super.key});
  @override
  State<AddHealthRecordScreen> createState() => _AddHealthRecordScreenState();
}

class _AddHealthRecordScreenState extends State<AddHealthRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _systolicCtrl = TextEditingController();
  final _diastolicCtrl = TextEditingController();
  final _heartRateCtrl = TextEditingController();
  final _bloodSugarCtrl = TextEditingController();
  final _tempCtrl = TextEditingController();
  final _spo2Ctrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = context.read<HealthProfileViewModel>().selectedProfile;
      if (profile != null) {
        if (profile.height > 0 && _heightCtrl.text.isEmpty) {
          _heightCtrl.text = profile.height.toStringAsFixed(0);
        }
        if (profile.weight > 0 && _weightCtrl.text.isEmpty) {
          _weightCtrl.text = profile.weight.toStringAsFixed(1);
        }
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _systolicCtrl.dispose();
    _diastolicCtrl.dispose();
    _heartRateCtrl.dispose();
    _bloodSugarCtrl.dispose();
    _tempCtrl.dispose();
    _spo2Ctrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double? get _liveBmi {
    final w = double.tryParse(_weightCtrl.text.replaceAll(',', '.'));
    final h = double.tryParse(_heightCtrl.text.replaceAll(',', '.'));
    if (w == null || h == null || w <= 0 || h <= 0) return null;
    return w / ((h / 100) * (h / 100));
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    final w = double.tryParse(_weightCtrl.text.replaceAll(',', '.'));
    final h = double.tryParse(_heightCtrl.text.replaceAll(',', '.'));
    final sys = int.tryParse(_systolicCtrl.text);
    final dia = int.tryParse(_diastolicCtrl.text);
    final hr = int.tryParse(_heartRateCtrl.text);
    final bs = double.tryParse(_bloodSugarCtrl.text.replaceAll(',', '.'));
    final temp = double.tryParse(_tempCtrl.text.replaceAll(',', '.'));
    final spo2 = double.tryParse(_spo2Ctrl.text.replaceAll(',', '.'));

    if (w == null && h == null && sys == null && dia == null && hr == null && bs == null && temp == null && spo2 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập ít nhất 1 chỉ số sức khỏe trước khi lưu'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final userId = context.read<AuthViewModel>().user?.uid ?? '';
    final profileId = context.read<HealthProfileViewModel>().selectedProfile?.id ?? '';
    final record = HealthRecordModel(
      id: '',
      profileId: profileId,
      userId: userId,
      weight: w,
      height: h,
      systolicBP: sys,
      diastolicBP: dia,
      heartRate: hr,
      bloodSugar: bs,
      temperature: temp,
      oxygenSaturation: spo2,
      notes: _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
      recordedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );
    await context.read<HealthRecordViewModel>().addRecord(record);
    if (mounted) {
      setState(() => _isLoading = false);
      context.pop();
    }
  }

  void _showMetricGuide({
    required String title,
    required IconData icon,
    required Color color,
    required String howToMeasure,
    required List<(String, String)> ranges,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: AppTextStyles.headlineSmall)),
                ],
              ),
              const SizedBox(height: 14),
              Text('Cách đo & ý nghĩa', style: AppTextStyles.titleMedium),
              const SizedBox(height: 4),
              Text(
                howToMeasure,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Text('Ngưỡng tham khảo', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              ...ranges.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(r.$1, style: AppTextStyles.bodyMedium)),
                      Text(
                        r.$2,
                        style: AppTextStyles.titleMedium.copyWith(color: color),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bmi = _liveBmi;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Ghi nhận chỉ số sức khỏe')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Section(
              title: 'Cân nặng & Chiều cao',
              onInfoTap: () => _showMetricGuide(
                title: 'Cân nặng, Chiều cao & BMI',
                icon: Icons.monitor_weight_outlined,
                color: AppColors.primary,
                howToMeasure:
                    'Đo cân nặng vào buổi sáng trước khi ăn để chính xác nhất. Từ cân nặng và chiều cao, hệ thống tự động tính chỉ số khối cơ thể (BMI).',
                ranges: const [
                  ('Thiếu cân', '< 18.5'),
                  ('Bình thường', '18.5 – 24.9'),
                  ('Thừa cân', '25.0 – 29.9'),
                  ('Béo phì', '≥ 30.0'),
                ],
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _InputField(
                        ctrl: _weightCtrl,
                        label: 'Cân nặng (kg)',
                        hint: 'VD: 65.5',
                        icon: Icons.monitor_weight_outlined,
                        keyboard: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InputField(
                        ctrl: _heightCtrl,
                        label: 'Chiều cao (cm)',
                        hint: 'VD: 170',
                        icon: Icons.height_rounded,
                        keyboard: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                if (bmi != null) ...[
                  const SizedBox(height: 12),
                  _BmiPreviewBanner(bmi: bmi),
                ],
              ],
            ),
            _Section(
              title: 'Huyết áp',
              onInfoTap: () => _showMetricGuide(
                title: 'Huyết áp (mmHg)',
                icon: Icons.favorite_outline_rounded,
                color: AppColors.bloodPressure,
                howToMeasure:
                    'Ngồi nghỉ 5 phút trước khi đo bằng máy đo huyết áp điện tử hoặc cơ. Số trên là Tâm thu (SYS), số dưới là Tâm trương (DIA).',
                ranges: const [
                  ('Bình thường', '< 120 / < 80 mmHg'),
                  ('Tiền tăng huyết áp', '120–129 / < 80 mmHg'),
                  ('Tăng huyết áp', '≥ 130 / ≥ 80 mmHg'),
                  ('Huyết áp thấp', '< 90 / < 60 mmHg'),
                ],
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _InputField(
                        ctrl: _systolicCtrl,
                        label: 'Tâm thu (mmHg)',
                        hint: '120',
                        helper: 'Chuẩn: 90–120',
                        icon: Icons.favorite_outline,
                        keyboard: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InputField(
                        ctrl: _diastolicCtrl,
                        label: 'Tâm trương (mmHg)',
                        hint: '80',
                        helper: 'Chuẩn: 60–80',
                        icon: Icons.favorite_outline,
                        keyboard: TextInputType.number,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            _Section(
              title: 'Các chỉ số sinh hiệu',
              onInfoTap: () => _showMetricGuide(
                title: 'Chỉ số sinh hiệu',
                icon: Icons.monitor_heart_outlined,
                color: AppColors.heartRate,
                howToMeasure:
                    'Đo bằng đồng hồ thông minh, máy đo đường huyết cá nhân, nhiệt kế hoặc máy đo SpO2 kẹp ngón tay.',
                ranges: const [
                  ('Nhịp tim nghỉ ngơi', '60 – 100 bpm'),
                  ('Đường huyết lúc đói', '3.9 – 5.5 mmol/L'),
                  ('Nhiệt độ cơ thể', '36.1 – 37.2 °C'),
                  ('SpO2 (Oxy máu)', '95 – 100 %'),
                ],
              ),
              children: [
                _InputField(
                  ctrl: _heartRateCtrl,
                  label: 'Nhịp tim (bpm)',
                  hint: 'VD: 75',
                  helper: 'Bình thường khi nghỉ: 60 – 100 bpm',
                  icon: Icons.monitor_heart_outlined,
                  keyboard: TextInputType.number,
                ),
                const SizedBox(height: 14),
                _InputField(
                  ctrl: _bloodSugarCtrl,
                  label: 'Đường huyết (mmol/L)',
                  hint: 'VD: 5.2',
                  helper: 'Lúc đói bình thường: 3.9 – 5.5 mmol/L',
                  icon: Icons.bloodtype_outlined,
                  keyboard: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 14),
                _InputField(
                  ctrl: _tempCtrl,
                  label: 'Nhiệt độ cơ thể (°C)',
                  hint: 'VD: 36.6',
                  helper: 'Bình thường: 36.1 – 37.2 °C',
                  icon: Icons.thermostat_outlined,
                  keyboard: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 14),
                _InputField(
                  ctrl: _spo2Ctrl,
                  label: 'Độ bão hòa oxy SpO2 (%)',
                  hint: 'VD: 98',
                  helper: 'Bình thường: 95 – 100%',
                  icon: Icons.air_outlined,
                  keyboard: TextInputType.number,
                ),
              ],
            ),
            _Section(
              title: 'Ghi chú tình trạng',
              children: [
                _InputField(
                  ctrl: _notesCtrl,
                  label: 'Ghi chú',
                  hint: 'Cảm thấy thế nào sau khi đo (VD: đo trước bữa sáng)...',
                  icon: Icons.note_outlined,
                  maxLines: 3,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                gradient: _isLoading ? null : AppColors.primaryGradient,
                color: _isLoading ? AppColors.primary.withValues(alpha: 0.6) : null,
                borderRadius: BorderRadius.circular(16),
                boxShadow: _isLoading ? null : AppColors.coloredShadow(AppColors.primary),
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                      )
                    : const Text('Lưu chỉ số'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _BmiPreviewBanner extends StatelessWidget {
  final double bmi;
  const _BmiPreviewBanner({required this.bmi});

  @override
  Widget build(BuildContext context) {
    final category = HealthCalculator.getBMICategory(bmi);
    final colorStr = HealthCalculator.getBMIColor(bmi);
    final color = colorStr == 'success'
        ? AppColors.success
        : colorStr == 'warning'
            ? AppColors.warning
            : colorStr == 'error'
                ? AppColors.error
                : AppColors.info;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.calculate_rounded, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            'BMI ước tính: ${HealthCalculator.formatBMI(bmi)}',
            style: AppTextStyles.titleMedium.copyWith(color: color),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              category,
              style: AppTextStyles.bodySmall.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final VoidCallback? onInfoTap;

  const _Section({
    required this.title,
    required this.children,
    this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8, left: 4, right: 4),
          child: Row(
            children: [
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (onInfoTap != null) ...[
                const Spacer(),
                InkWell(
                  onTap: onInfoTap,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.help_outline_rounded, size: 16, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          'Hướng dẫn',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
            boxShadow: AppColors.softShadow,
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final String hint;
  final String? helper;
  final IconData icon;
  final TextInputType? keyboard;
  final int? maxLines;
  final ValueChanged<String>? onChanged;

  const _InputField({
    required this.ctrl,
    required this.label,
    required this.hint,
    required this.icon,
    this.helper,
    this.keyboard,
    this.maxLines,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      maxLines: maxLines ?? 1,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        helperStyle: AppTextStyles.bodySmall.copyWith(fontSize: 11),
        prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
      ),
    );
  }
}
