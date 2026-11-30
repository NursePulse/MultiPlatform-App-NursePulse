import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/analytics/analytics.dart';
import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/localization/locale_notifier.dart';
import 'core/localization/app_strings.dart';
import 'features/iam/application/auth_notifier.dart';
import 'features/iam/domain/user.dart';

void main() {
  final container = ProviderContainer();
  // MOB-03: unhandled errors are reported as app_error (type only, no details).
  final previousOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    container.read(analyticsProvider).track(MobileEvents.appError, {
      'screen': details.library ?? 'unknown',
      'error_type': details.exception.runtimeType.toString(),
    });
    previousOnError?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    container.read(analyticsProvider).track(MobileEvents.appError, {
      'screen': 'platform',
      'error_type': error.runtimeType.toString(),
    });
    return false;
  };
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const NursePulseApp(),
    ),
  );
}

class NursePulseApp extends ConsumerStatefulWidget {
  const NursePulseApp({super.key});

  @override
  ConsumerState<NursePulseApp> createState() => _NursePulseAppState();
}

class _NursePulseAppState extends ConsumerState<NursePulseApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => mounted
          ? ref.read(analyticsProvider).track(MobileEvents.appOpened)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(
        role: ViewModeX.fromRole(
          ref.watch(authNotifierProvider).user?.primaryRole ?? '',
        ),
      ),
      locale: ref.watch(localeProvider),
      supportedLocales: const [Locale('en'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Approved light UI with evergreen headers and clinical status colors.
      themeMode: ThemeMode.light,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: AppLanguage(locale: ref.watch(localeProvider), child: child!),
      ),
      routerConfig: router,
    );
  }
}
