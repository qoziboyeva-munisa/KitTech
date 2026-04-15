import 'package:boilerplate/core/utils/app_state_wrapper.dart';
import 'package:boilerplate/features/home/presentation/screens/home_screen.dart';
import 'package:boilerplate/features/materials/presentation/screens/materials_screen.dart';
import 'package:boilerplate/features/progress/presentation/screens/progress_screen.dart';
import 'package:boilerplate/features/shared_products/presentation/screens/shared_products_screen.dart';
import 'package:boilerplate/features/shared_products/presentation/screens/share_product_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  static final switchTab = ValueNotifier<int?>(null);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    MainNavigation.switchTab.addListener(_onSwitchTab);
  }

  void _onSwitchTab() {
    final idx = MainNavigation.switchTab.value;
    if (idx != null && mounted) {
      setState(() => _currentIndex = idx);
      MainNavigation.switchTab.value = null;
    }
  }

  @override
  void dispose() {
    MainNavigation.switchTab.removeListener(_onSwitchTab);
    super.dispose();
  }

  final List<Widget> _screens = [
    const HomeScreen(),
    const MaterialsScreen(),
    const SharedProductsScreen(),
    const ShareProductScreen(),
    const ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return AppStateWrapper(
      builder: (colors, texts, colorScheme) => Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 16.r,
                offset: Offset(0, -2.h),
              ),
            ],
          ),
          child: SafeArea(
            child: SizedBox(
              height: 64.h,
              child: Row(
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: tr('nav_home'),
                    isSelected: _currentIndex == 0,
                    onTap: () => setState(() => _currentIndex = 0),
                    colors: colors,
                  ),
                  _NavItem(
                    icon: Icons.inventory_2_rounded,
                    label: tr('nav_materials'),
                    isSelected: _currentIndex == 1,
                    onTap: () => setState(() => _currentIndex = 1),
                    colors: colors,
                  ),
                  // Center elevated CREATE button
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _currentIndex = 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44.w,
                            height: 44.w,
                            decoration: BoxDecoration(
                              color: colors.primaryLight,
                              borderRadius: BorderRadius.circular(14.r),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.primaryLight.withValues(alpha: 0.35),
                                  blurRadius: 10.r,
                                  offset: Offset(0, 4.h),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              color: colors.white,
                              size: 26.sp,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            tr('nav_create'),
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: _currentIndex == 3
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: _currentIndex == 3
                                  ? colors.blue
                                  : colors.mutedForegroundLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _NavItem(
                    icon: Icons.photo_library_rounded,
                    label: tr('nav_gallery'),
                    isSelected: _currentIndex == 2,
                    onTap: () => setState(() => _currentIndex = 2),
                    colors: colors,
                  ),
                  _NavItem(
                    icon: Icons.bar_chart_rounded,
                    label: tr('nav_progress'),
                    isSelected: _currentIndex == 4,
                    onTap: () => setState(() => _currentIndex = 4),
                    colors: colors,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final dynamic colors;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.blue.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                icon,
                size: 22.sp,
                color: isSelected ? colors.blue : colors.mutedForegroundLight,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? colors.blue : colors.mutedForegroundLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
