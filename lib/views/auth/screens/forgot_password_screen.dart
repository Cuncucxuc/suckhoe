import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../widgets/auth_text_field.dart';

enum _ForgotStep { enterEmail, recoverPassword, resetSuccess }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  _ForgotStep _step = _ForgotStep.enterEmail;
  String _verifiedEmail = '';
  bool _notRegistered = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyEmail() async {
    if (!_emailFormKey.currentState!.validate()) return;
    final email = _emailCtrl.text.trim();
    setState(() => _notRegistered = false);

    final auth = context.read<AuthViewModel>();
    final exists = await auth.checkEmailRegistered(email);
    if (!mounted) return;

    if (exists == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Không thể kiểm tra email, vui lòng thử lại.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (exists) {
      setState(() {
        _verifiedEmail = email;
        _notRegistered = false;
        _step = _ForgotStep.recoverPassword;
      });
    } else {
      setState(() => _notRegistered = true);
    }
  }

  Future<void> _submitNewPassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    final auth = context.read<AuthViewModel>();
    final success = await auth.updatePasswordByEmail(
      email: _verifiedEmail,
      newPassword: _newPassCtrl.text.trim(),
    );
    if (!mounted) return;
    if (success) {
      setState(() => _step = _ForgotStep.resetSuccess);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Không thể đặt lại mật khẩu.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFD1FAE5), AppColors.background],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, size: 20),
                      onPressed: () {
                        if (_step == _ForgotStep.recoverPassword) {
                          setState(() => _step = _ForgotStep.enterEmail);
                        } else {
                          context.go('/login');
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_step == _ForgotStep.enterEmail)
                    _buildEnterEmail()
                  else if (_step == _ForgotStep.recoverPassword)
                    _buildRecoverPassword()
                  else
                    _buildSuccess(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnterEmail() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppColors.coloredShadow(AppColors.primary),
          ),
          child: const Icon(Icons.lock_reset_rounded, size: 34, color: Colors.white),
        ),
        const SizedBox(height: 20),
        Text('Quên mật khẩu?', style: AppTextStyles.displayMedium),
        const SizedBox(height: 8),
        Text(
          'Nhập email tài khoản đã đăng ký để đặt lại mật khẩu mới.',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
            boxShadow: AppColors.softShadow,
          ),
          child: Form(
            key: _emailFormKey,
            child: Column(
              children: [
                AuthTextField(
                  controller: _emailCtrl,
                  label: 'Email',
                  hint: 'nguyenvana@gmail.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                if (_notRegistered) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.errorLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tài khoản chưa được đăng ký. Hãy chuyển sang đăng ký ngay!',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => context.go('/register'),
                            icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                            label: const Text('Đăng ký ngay'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              side: const BorderSide(color: AppColors.error),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Consumer<AuthViewModel>(
                  builder: (_, auth, child) {
                    final isLoading = auth.isLoading;
                    return Container(
                      width: double.infinity,
                      height: 54,
                      decoration: BoxDecoration(
                        gradient: isLoading ? null : AppColors.primaryGradient,
                        color: isLoading ? AppColors.primary.withValues(alpha: 0.6) : null,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: isLoading ? null : AppColors.coloredShadow(AppColors.primary),
                      ),
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _verifyEmail,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                              )
                            : const Text('Tiếp tục'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecoverPassword() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
        boxShadow: AppColors.softShadow,
      ),
      child: Form(
        key: _passwordFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.verified_user_rounded, size: 34, color: AppColors.primary),
            ),
            const SizedBox(height: 18),
            Text('Đặt lại mật khẩu mới', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.email_rounded, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _verifiedEmail,
                      style: AppTextStyles.titleMedium.copyWith(color: AppColors.primaryDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AuthTextField(
              controller: _newPassCtrl,
              label: 'Mật khẩu mới',
              hint: 'Tối thiểu 6 ký tự',
              icon: Icons.lock_outline_rounded,
              obscureText: _obscureNew,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNew ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              controller: _confirmPassCtrl,
              label: 'Nhập lại mật khẩu mới',
              hint: 'Xác nhận mật khẩu mới',
              icon: Icons.lock_reset_rounded,
              obscureText: _obscureConfirm,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
              validator: (v) => Validators.confirmPassword(v, _newPassCtrl.text),
            ),
            const SizedBox(height: 24),
            Consumer<AuthViewModel>(
              builder: (_, auth, child) {
                final isLoading = auth.isLoading;
                return Container(
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: isLoading ? null : AppColors.primaryGradient,
                    color: isLoading ? AppColors.primary.withValues(alpha: 0.6) : null,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isLoading ? null : AppColors.coloredShadow(AppColors.primary),
                  ),
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submitNewPassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                          )
                        : const Text('Xác nhận đổi mật khẩu'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: AppColors.successLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_rounded, size: 46, color: AppColors.success),
          ),
          const SizedBox(height: 20),
          Text('Đổi mật khẩu thành công!', style: AppTextStyles.headlineLarge, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          Text(
            'Mật khẩu của tài khoản $_verifiedEmail đã được cập nhật. Bạn có thể đăng nhập ngay bằng mật khẩu mới.',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppColors.coloredShadow(AppColors.primary),
            ),
            child: ElevatedButton(
              onPressed: () => context.go('/login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ),
              child: const Text('Quay lại đăng nhập'),
            ),
          ),
        ],
      ),
    );
  }
}
