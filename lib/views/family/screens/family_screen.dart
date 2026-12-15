import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/family_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/family_viewmodel.dart';
import 'family_member_detail_screen.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final uid = context.read<AuthViewModel>().user?.uid;
    if (uid == null) return;
    await context.read<FamilyViewModel>().loadFamily(uid);
  }

  Future<void> _showCreateFamilyDialog() async {
    final nameCtrl = TextEditingController(text: 'Gia đình của tôi');
    final user = context.read<AuthViewModel>().user;
    if (user == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tạo nhóm gia đình'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Tên gia đình',
            hintText: 'VD: Gia đình nhà Nguyễn',
          ),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Tạo nhóm'),
          ),
        ],
      ),
    );

    final familyName = nameCtrl.text.trim();
    nameCtrl.dispose();

    if (confirmed != true || !mounted) return;

    final vm = context.read<FamilyViewModel>();
    final ok = await vm.createFamily(name: familyName, owner: user);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Đã tạo nhóm gia đình! Hãy chia sẻ mã 6 ký tự cho thành viên.'
              : (vm.errorMessage ?? 'Không thể tạo nhóm gia đình'),
        ),
        backgroundColor: ok ? AppColors.success : AppColors.error,
      ),
    );
  }

  Future<void> _showJoinFamilyDialog() async {
    final codeCtrl = TextEditingController();
    String selectedRole = 'child';
    final user = context.read<AuthViewModel>().user;
    if (user == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tham gia bằng mã nhóm'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: codeCtrl,
                maxLength: 6,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Mã nhóm (6 ký tự)',
                  hintText: 'VD: SK8492',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 16),
              Text('Vai trò của bạn', style: AppTextStyles.labelMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Con cái'),
                      selected: selectedRole == 'child',
                      onSelected: (_) => setDialogState(() => selectedRole = 'child'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Phụ huynh'),
                      selected: selectedRole == 'parent',
                      onSelected: (_) => setDialogState(() => selectedRole = 'parent'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Tham gia'),
            ),
          ],
        ),
      ),
    );

    final code = codeCtrl.text.trim();
    codeCtrl.dispose();

    if (confirmed != true || !mounted) return;

    final vm = context.read<FamilyViewModel>();
    final ok = await vm.joinFamilyByCode(
      inviteCode: code,
      user: user,
      role: selectedRole,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Tham gia nhóm gia đình thành công!'
              : (vm.errorMessage ?? 'Không thể tham gia nhóm'),
        ),
        backgroundColor: ok ? AppColors.success : AppColors.error,
      ),
    );
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã sao chép mã nhóm: $code'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<void> _confirmRemoveMember(FamilyMemberModel member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa thành viên'),
        content: Text('Bạn có chắc muốn xóa ${member.fullName} khỏi gia đình không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await context.read<FamilyViewModel>().removeMember(member.uid);
  }

  Future<void> _confirmLeaveFamily(String currentUid) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rời nhóm gia đình'),
        content: const Text('Bạn có chắc muốn rời khỏi nhóm gia đình hiện tại không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Rời nhóm', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await context.read<FamilyViewModel>().leaveFamily(currentUid);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final familyVm = context.watch<FamilyViewModel>();
    final currentUid = auth.user?.uid;
    final family = familyVm.family;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Gia đình')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: familyVm.isLoading && family == null
            ? const Center(child: CircularProgressIndicator())
            : family == null
                ? _buildEmptyFamilyView()
                : _buildFamilyDashboard(family, familyVm, currentUid),
      ),
    );
  }

  Widget _buildEmptyFamilyView() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppColors.coloredShadow(AppColors.primary),
          ),
          child: Column(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.family_restroom_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Quản lý sức khỏe Gia đình',
                style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Bố mẹ tạo nhóm để nhận mã 6 ký tự. Con cái nhập mã để tham gia và đồng bộ mức tiêu thụ theo ngày & tuần.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _showCreateFamilyDialog,
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: const Text('Tạo nhóm gia đình (Phụ huynh)'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _showJoinFamilyDialog,
            icon: const Icon(Icons.qr_code_rounded),
            label: const Text('Tham gia bằng mã 6 ký tự'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFamilyDashboard(
    FamilyModel family,
    FamilyViewModel familyVm,
    String? currentUid,
  ) {
    final isParent = familyVm.isParent(currentUid);
    final spacedCode = family.inviteCode.split('').join(' ');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.coloredShadow(AppColors.primary),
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
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.family_restroom_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          family.name,
                          style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${family.members.length} thành viên · ${isParent ? 'Phụ huynh' : 'Con cái'}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mã mời vào gia đình',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            spacedCode,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _copyCode(family.inviteCode),
                      icon: const Icon(Icons.copy_rounded, color: Colors.white),
                      tooltip: 'Sao chép mã',
                    ),
                    if (isParent)
                      IconButton(
                        onPressed: () async {
                          final ok = await familyVm.regenerateInviteCode();
                          if (!mounted) return;
                          if (ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Đã tạo mã mời mới!'),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                        tooltip: 'Đổi mã mới',
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Thành viên (${family.members.length})', style: AppTextStyles.headlineSmall),
            if (isParent)
              Text(
                'Chạm để xem chi tiết',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ...family.members.map((member) {
          final isMe = member.uid == currentUid;
          final initial = member.fullName.isNotEmpty
              ? member.fullName.substring(0, 1).toUpperCase()
              : '?';
          final badgeColor = member.isParent ? AppColors.primary : AppColors.water;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.divider.withValues(alpha: 0.55)),
              boxShadow: AppColors.softShadow,
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              onTap: isParent
                  ? () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FamilyMemberDetailScreen(member: member),
                        ),
                      )
                  : null,
              leading: CircleAvatar(
                backgroundColor: badgeColor.withValues(alpha: 0.15),
                child: Text(
                  initial,
                  style: TextStyle(color: badgeColor, fontWeight: FontWeight.w700),
                ),
              ),
              title: Row(
                children: [
                  Flexible(
                    child: Text(
                      isMe ? '${member.fullName} (Bạn)' : member.fullName,
                      style: AppTextStyles.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      member.roleLabel,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              subtitle: Text(member.email, style: AppTextStyles.bodySmall),
              trailing: isParent && !isMe
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.person_remove_outlined,
                            color: AppColors.error,
                            size: 20,
                          ),
                          onPressed: () => _confirmRemoveMember(member),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ],
                    )
                  : isParent
                      ? const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.onSurfaceVariant,
                        )
                      : null,
            ),
          );
        }),
        const SizedBox(height: 16),
        if (currentUid != null)
          OutlinedButton.icon(
            onPressed: () => _confirmLeaveFamily(currentUid),
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            label: const Text(
              'Rời nhóm gia đình',
              style: TextStyle(color: AppColors.error),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 13),
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.45)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}
