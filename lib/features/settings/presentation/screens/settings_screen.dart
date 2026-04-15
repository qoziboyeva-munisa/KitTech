import 'package:boilerplate/core/services/progress_sync_service.dart';
import 'package:boilerplate/core/services/supabase_service.dart';
import 'package:boilerplate/core/utils/app_state_wrapper.dart';
import 'package:boilerplate/core/design_system/app_colors.dart';
import 'package:boilerplate/features/auth/presentation/screens/login_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Settings screen for app configuration
/// Follows clean architecture pattern
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = 'uz';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    setState(() {
      _selectedLanguage = context.locale.languageCode;
    });
  }

  Future<void> _logout() async {
    await ProgressSyncService.saveToCloud();
    await SupabaseService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _changeLanguage(String languageCode) async {
    if (mounted) {
      setState(() {
        _selectedLanguage = languageCode;
      });
      final countryCode = const {'uz': 'UZ', 'en': 'US', 'ru': 'RU'}[languageCode]!;
      await context.setLocale(Locale(languageCode, countryCode));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppStateWrapper(
        builder: (colors, texts, colorScheme) => SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                decoration: BoxDecoration(
                  color: colors.lightBlue,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8.r,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    if (Navigator.of(context).canPop())
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: EdgeInsets.all(6.r),
                          margin: EdgeInsets.only(right: 10.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 6.r,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: colors.blue,
                            size: 20.sp,
                          ),
                        ),
                      ),
                    Icon(
                      Icons.settings_rounded,
                      color: colors.blue,
                      size: 28.sp,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('settings_title'),
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                              color: colors.primaryLight,
                            ),
                          ),
                          Text(
                            tr('settings_subtitle'),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: colors.mutedForegroundLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Settings Content
              Expanded(
                child: ListView(
                  padding: EdgeInsets.all(20.r),
                  children: [
                    // Language Section
                    _SectionCard(
                      colors: colors,
                      icon: Icons.language_rounded,
                      title: tr('settings_language'),
                      child: Column(
                        children: [
                          _LanguageOption(
                            language: tr('lang_uzbek'),
                            code: 'uz',
                            isSelected: _selectedLanguage == 'uz',
                            onTap: () => _changeLanguage('uz'),
                            colors: colors,
                          ),
                          SizedBox(height: 10.h),
                          _LanguageOption(
                            language: tr('lang_english'),
                            code: 'en',
                            isSelected: _selectedLanguage == 'en',
                            onTap: () => _changeLanguage('en'),
                            colors: colors,
                          ),
                          SizedBox(height: 10.h),
                          _LanguageOption(
                            language: tr('lang_russian'),
                            code: 'ru',
                            isSelected: _selectedLanguage == 'ru',
                            onTap: () => _changeLanguage('ru'),
                            colors: colors,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    // // Theme Section
                    // _SectionCard(
                    //   colors: colors,
                    //   icon: Icons.palette_rounded,
                    //   title: tr('settings_theme'),
                    //   child: Column(
                    //     children: [
                    //       _ThemeOption(
                    //         label: tr('theme_light'),
                    //         icon: Icons.light_mode_rounded,
                    //         isSelected: themeMode == ThemeMode.light,
                    //         onTap: () =>
                    //             context.read<ThemeManagerCubit>().setLightTheme(),
                    //         colors: colors,
                    //       ),
                    //       SizedBox(height: 10.h),
                    //       _ThemeOption(
                    //         label: tr('theme_dark'),
                    //         icon: Icons.dark_mode_rounded,
                    //         isSelected: themeMode == ThemeMode.dark,
                    //         onTap: () =>
                    //             context.read<ThemeManagerCubit>().setDarkTheme(),
                    //         colors: colors,
                    //       ),
                    //       SizedBox(height: 10.h),
                    //       _ThemeOption(
                    //         label: tr('theme_system'),
                    //         icon: Icons.settings_suggest_rounded,
                    //         isSelected: themeMode == ThemeMode.system,
                    //         onTap: () =>
                    //             context.read<ThemeManagerCubit>().setSystemTheme(),
                    //         colors: colors,
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    // SizedBox(height: 16.h),
                    // Logout Section
                    GestureDetector(
                      onTap: _logout,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFef4444).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: const Color(0xFFef4444).withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout_rounded, color: const Color(0xFFef4444), size: 20.sp),
                            SizedBox(width: 8.w),
                            Text(
                              tr('settings_logout'),
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFef4444),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    // App Info Section
                    _SectionCard(
                      colors: colors,
                      icon: Icons.info_outline_rounded,
                      title: tr('settings_about'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('app_name'),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: colors.primaryLight,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            tr('settings_version'),
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: colors.mutedForegroundLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final AppColors colors;
  final IconData icon;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.colors,
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: colors.blue, size: 22.sp),
              SizedBox(width: 10.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                  color: colors.primaryLight,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          child,
        ],
      ),
    );
  }
}

/// Language option widget
class _LanguageOption extends StatelessWidget {
  final String language;
  final String code;
  final bool isSelected;
  final VoidCallback onTap;
  final AppColors colors;

  const _LanguageOption({
    required this.language,
    required this.code,
    required this.isSelected,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: isSelected ? colors.softBlue : colors.lightBlue,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? colors.blue : colors.borderLight,
            width: isSelected ? 2.w : 1.w,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                language,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? colors.blue : colors.primaryLight,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: colors.blue, size: 20.sp),
          ],
        ),
      ),
    );
  }
}
