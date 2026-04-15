import 'package:boilerplate/core/design_system/app_theme.dart';
import 'package:boilerplate/core/services/supabase_service.dart';
import 'package:boilerplate/core/utils/app_router.dart';
import 'package:boilerplate/core/utils/theme_manager.dart';
import 'package:boilerplate/core/splash/splash_screen.dart';
import 'package:boilerplate/core/widgets/connectivity_wrapper.dart';
import 'package:boilerplate/infrastructure/injector/injector.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await SupabaseService.initialize();
  setupInjector();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [BlocProvider(create: (context) => ThemeManagerCubit())],
      child: BlocBuilder<ThemeManagerCubit, ThemeMode>(
        builder: (context, state) => EasyLocalization(
          supportedLocales: const [
            Locale('uz', 'UZ'),
            Locale('en', 'US'),
            Locale('ru', 'RU'),
          ],
          path: 'assets/translations',
          fallbackLocale: const Locale('uz', 'UZ'),
          startLocale: const Locale('uz', 'UZ'),
          child: ScreenUtilInit(
            designSize: Size(375, 812),
            minTextAdapt: true,
            splitScreenMode: true,
            child: Builder(
              builder: (context) => MaterialApp(
                key: ValueKey(
                  context.locale.toString(),
                ), // Force rebuild on locale change
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                onGenerateTitle: (context) => tr('app_name'),
                navigatorKey: AppRouter.navigatorKey,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme.copyWith(
                  splashColor: Colors.transparent,
                  dividerColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                ),
                darkTheme: AppTheme.darkTheme.copyWith(
                  splashColor: Colors.transparent,
                  dividerColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                ),
                themeMode: state,
                builder: (context, child) => ConnectivityWrapper(child: child ?? const SplashScreen()),
                home: const SplashScreen(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
