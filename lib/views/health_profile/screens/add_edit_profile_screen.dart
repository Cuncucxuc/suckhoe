import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/health_profile_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/health_profile_viewmodel.dart';

class AddEditProfileScreen extends StatefulWidget {
  final String? profileId;
  const AddEditProfileScreen({super.key, this.profileId});
  @override
  State<AddEditProfileScreen> createState() => _AddEditProfileScreenState();
}

class _AddEditProfileScreenState extends State<AddEditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _emergencyCtrl = TextEditingController();
  final _emergencyPhoneCtrl = TextEditingController();
  String _gender = 'male';
  String _bloodType = 'O+';
  DateTime _dob = DateTime(1995, 1, 1);
  bool _isLoading = false;

  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  bool get _isEditing => widget.profileId != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_isEditing) {
        final profiles = context.read<HealthProfileViewModel>().profiles;
        if (profiles.isEmpty) return;
        final p = profiles.firstWhere(
          (p) => p.id == widget.profileId,
          orElse: () => profiles.first,
        );
        _nameCtrl.text = p.fullName;
        _heightCtrl.text = p.height.toString();
        _weightCtrl.text = p.weight.toString();
        _emergencyCtrl.text = p.emergencyContact ?? '';
        _emergencyPhoneCtrl.text = p.emergencyPhone ?? '';
        setState(() {
          _gender = p.gender;
          _bloodType = p.bloodType;
          _dob = p.dateOfBirth;
        });
      } else {
        final userName = context.read<AuthViewModel>().user?.fullName ?? '';
        if (userName.isNotEmpty) {
          _nameCtrl.text = userName;
        }
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _emergencyCtrl.dispose();
    _emergencyPhoneCtrl.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final userId = context.read<AuthViewModel>().user?.uid ?? '';
    final profile = HealthProfileModel(
      id: widget.profileId ?? '',
      userId: userId,
      fullName: _nameCtrl.text.trim(),
      gender: _gender,
      dateOfBirth: _dob,
      height: double.parse(_heightCtrl.text.trim()),
      weight: double.parse(_weightCtrl.text.trim()),
      bloodType: _bloodType,
      relationship: 'self',
      emergencyContact: _emergencyCtrl.text.isNotEmpty ? _emergencyCtrl.text.trim() : null,
      emergencyPhone: _emergencyPhoneCtrl.text.isNotEmpty ? _emergencyPhoneCtrl.text.trim() : null,
      isDefault: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    if (_isEditing) {
      await context.read<HealthProfileViewModel>().updateProfile(profile);
    } else {
      await context.read<HealthProfileViewModel>().addProfile(profile);
    }
    if (mounted) {
      setState(() => _isLoading = false);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Chỉnh sửa hồ sơ sức khỏe' : 'Tạo hồ sơ sức khỏe'),
      ),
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
                    decoration: const InputDecoration(labelText: 'Họ và tên *', hintText: 'Nguyễn Văn A', prefixIcon: Icon(Icons.person_outline)),
                    validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập họ tên' : null,
                  ),
                  const SizedBox(height: 16),
                  Text('Giới tính', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 8),
                  RadioGroup<String>(
                    groupValue: _gender,
                    onChanged: (v) {
                      if (v != null) setState(() => _gender = v);
                    },
                    child: const Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: Text('Nam'),
                            value: 'male',
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: Text('Nữ'),
                            value: 'female',
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.cake_outlined, color: AppColors.primary),
                    title: const Text('Ngày sinh'),
                    subtitle: Text('${_dob.day}/${_dob.month}/${_dob.year}'),
                    trailing: TextButton(onPressed: _pickDate, child: const Text('Thay đổi')),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _heightCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Chiều cao (cm) *', hintText: '170', prefixIcon: Icon(Icons.height_rounded)),
                          validator: (v) {
                            final parsed = double.tryParse(v?.trim() ?? '');
                            if (parsed == null || parsed <= 0) return 'Không hợp lệ';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _weightCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Cân nặng (kg) *', hintText: '65', prefixIcon: Icon(Icons.monitor_weight_outlined)),
                          validator: (v) {
                            final parsed = double.tryParse(v?.trim() ?? '');
                            if (parsed == null || parsed <= 0) return 'Không hợp lệ';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _bloodType,
                    decoration: const InputDecoration(labelText: 'Nhóm máu', prefixIcon: Icon(Icons.bloodtype_outlined)),
                    items: _bloodTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) => setState(() => _bloodType = v!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emergencyCtrl,
                    decoration: const InputDecoration(labelText: 'Tên người liên hệ khẩn cấp (tùy chọn)', prefixIcon: Icon(Icons.person_pin_outlined)),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emergencyPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Số điện thoại khẩn cấp', prefixIcon: Icon(Icons.phone_outlined)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : Text(_isEditing ? 'Cập nhật' : 'Tạo hồ sơ'),
            ),
          ],
        ),
      ),
    );
  }
}
