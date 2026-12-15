import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/family_viewmodel.dart';
import '../../../viewmodels/health_profile_viewmodel.dart';
import '../../home/screens/home_screen.dart';
import '../../health_records/screens/health_records_screen.dart';
import '../../activity/screens/activity_screen.dart';
import '../../chat/widgets/floating_ai_bubble.dart';
import '../../family/screens/family_screen.dart';
import '../../profile/screens/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _direction = 1;
  late final AnimationController _transitionCtrl;
  late final Animation<double> _fadeAnim;

  final List<Widget> _screens = const [
    HomeScreen(),
    HealthRecordsScreen(),
    ActivityScreen(),
    FamilyScreen(),
    ProfileScreen(),
  ];

  static const List<_NavConfig> _navItems = [
    _NavConfig(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Trang chủ',
    ),
    _NavConfig(
      icon: Icons.monitor_heart_outlined,
      activeIcon: Icons.monitor_heart_rounded,
      label: 'Sức khỏe',
    ),
    _NavConfig(
      icon: Icons.directions_run_rounded,
      activeIcon: Icons.directions_run_rounded,
      label: 'Hoạt động',
    ),
    _NavConfig(
      icon: Icons.family_restroom_outlined,
      activeIcon: Icons.family_restroom_rounded,
      label: 'Gia đình',
    ),
    _NavConfig(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Hồ sơ',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _transitionCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      value: 1.0,
    );
    _fadeAnim = CurvedAnimation(
      parent: _transitionCtrl,
      curve: Curves.easeOutCubic,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthViewModel>().user?.uid;
      if (userId != null) {
        context.read<HealthProfileViewModel>().loadProfiles(userId);
        context.read<FamilyViewModel>().startListeningIncomingReminders(userId);
      }
    });
  }

  @override
  void dispose() {
    _transitionCtrl.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.selectionClick();
    setState(() {
      _direction = index > _currentIndex ? 1 : -1;
      _currentIndex = index;
    });
    _transitionCtrl.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _fadeAnim,
            builder: (context, child) {
              final slideX = (1.0 - _fadeAnim.value) * 0.03 * _direction;
              final opacity = 0.72 + (_fadeAnim.value * 0.28);
              return FractionalTranslation(
                translation: Offset(slideX, 0),
                child: Opacity(opacity: opacity, child: child),
              );
            },
            child: IndexedStack(index: _currentIndex, children: _screens),
          ),
          const FloatingAiBubble(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.divider.withValues(alpha: 0.6)),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: SizedBox(
              height: 54,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth / _navItems.length;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        left: _currentIndex * itemWidth + 3,
                        top: 0,
                        bottom: 0,
                        width: itemWidth - 6,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      Row(
                        children: List.generate(_navItems.length, (i) {
                          final item = _navItems[i];
                          return Expanded(
                            child: _NavItem(
                              icon: item.icon,
                              activeIcon: item.activeIcon,
                              label: item.label,
                              isSelected: i == _currentIndex,
                              onTap: () => _onTabSelected(i),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavConfig {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavConfig({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutBack,
              child: Icon(
                isSelected ? activeIcon : icon,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.onSurfaceVariant,
                size: 22,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.primaryDark
                    : AppColors.onSurfaceVariant,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
