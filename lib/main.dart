import 'dart:async';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hamro_futsal/features/services/presentation/widgets/subscription_required_gate.dart';
import 'package:hamro_futsal/core/date_time/app_calendar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/config/app_environment.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/api/client.dart';
import 'package:hamro_futsal/core/cache/hive/hive_cache_service.dart';
import 'package:hamro_futsal/core/firebase/firebase_platform_support.dart';
import 'package:hamro_futsal/core/helper/crash_reporter.dart';
import 'package:hamro_futsal/core/helper/fcm_helper.dart';
import 'package:hamro_futsal/core/helper/session_bootstrap.dart';
import 'package:hamro_futsal/core/helper/share_preferences.dart';
import 'package:hamro_futsal/core/l10n/app_language.dart';
import 'package:hamro_futsal/core/l10n/app_locale_controller.dart';
import 'package:hamro_futsal/core/l10n/generated/app_localizations.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/core/routers/app_routers.dart';
import 'package:hamro_futsal/core/routers/deep_link_service.dart';
import 'package:hamro_futsal/core/routers/notification_redirection.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/text_scaling.dart';
import 'package:hamro_futsal/core/theme/app_theme_controller.dart';
import 'package:hamro_futsal/features/app_update/data/repositories/app_update_repository_impl.dart';
import 'package:hamro_futsal/features/app_update/domain/usecase/check_app_update_use_case.dart';
import 'package:hamro_futsal/features/app_update/presentation/bloc/app_update_bloc.dart';
import 'package:hamro_futsal/features/app_update/presentation/widgets/app_update_gate.dart';
import 'package:hamro_futsal/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

// ignore: unnecessary_nullable_for_final_variable_declarations
const AppFlavor kAppFlavor =
    AppFlavor.staging; // Change this to the desired flavor for the build

void main() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  AppEnvironment.selected = kAppFlavor;
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  Object? envError;
  StackTrace? envStack;
  try {
    await AppEnvironment.load();
  } catch (error, stack) {
    envError = error;
    envStack = stack;
    debugPrint('$error');
    AppEnvironment.ensureInitialized();
  }

  bool firebaseReady = false;
  if (FirebasePlatformSupport.core) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      firebaseReady = true;
    } catch (error, stack) {
      debugPrint('Firebase initialization failed: $error\n$stack');
    }
  } else {
    debugPrint('Firebase is not configured for this platform.');
  }

  if (firebaseReady && FirebasePlatformSupport.crashlytics) {
    CrashReporter.install();
    if (envError != null) {
      FirebaseCrashlytics.instance.recordError(
        envError,
        envStack,
        fatal: false,
      );
    }
  }

  if (kDebugMode && envError != null) throw envError;

  bool hasLoggedIn = false;
  try {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await AppSettings().init(SharedPreferencesWrapper(preferences));
    await HiveCacheService.instance.init();
    AppThemeController.restore();
    AppLocaleController.restore();
    AppCalendarController.restore();

    hasLoggedIn = await SessionBootstrap.resolve();
  } catch (error, stack) {
    debugPrint('Session restore failed: $error\n$stack');
    if (firebaseReady && FirebasePlatformSupport.crashlytics) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: false);
    }
  }

  final String initialLocation = hasLoggedIn
      ? AppRouterParams.dashboard.path
      : AppRouterParams.login.path;

  runApp(MyApp(initialLocation: initialLocation));

  if (firebaseReady && FirebasePlatformSupport.messaging) {
    unawaited(
      FcmHelper().init().then((_) async {
        if (hasLoggedIn) {
          await FcmHelper().syncTokenAfterLogin();
        }
      }),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.initialLocation});

  final String initialLocation;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouters.router(
      widget.initialLocation,
      observers: Firebase.apps.isEmpty || !FirebasePlatformSupport.analytics
          ? const <NavigatorObserver>[]
          : <NavigatorObserver>[
              FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
            ],
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      FlutterNativeSplash.remove();
      flushPendingNotificationNavigation();
      DeepLinkService.instance.flush();
    });
    unawaited(DeepLinkService.instance.start());
  }

  @override
  Widget build(BuildContext context) {
    Client(
      logout: () async {
        _router.goNamed(AppRouterParams.login.name);
      },
    );
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? child) {
        return BlocProvider<AppUpdateBloc>(
          create: (_) =>
              AppUpdateBloc(CheckAppUpdateUseCase(AppUpdateRepositoryImpl())),
          child: ValueListenableBuilder<AppLanguage>(
            valueListenable: AppLocaleController.instance,
            builder: (BuildContext context, AppLanguage language, Widget? _) =>
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: AppThemeController.instance,
                  builder:
                      (BuildContext context, ThemeMode mode, Widget? child) {
                        return MaterialApp.router(
                          title: StringConstants.hamroFutsal,
                          debugShowCheckedModeBanner: false,
                          theme: FutsalTheme.lightTheme,
                          darkTheme: FutsalTheme.darkTheme,
                          themeMode: mode,
                          themeAnimationDuration: Duration.zero,
                          locale: language.locale,
                          localizationsDelegates: const [
                            AppLocalizations.delegate,
                            GlobalMaterialLocalizations.delegate,
                            GlobalCupertinoLocalizations.delegate,
                            GlobalWidgetsLocalizations.delegate,
                            FlutterQuillLocalizations.delegate,
                          ],
                          supportedLocales: AppLanguage.supportedLocales,
                          routerConfig: _router,
                          builder: (BuildContext context, Widget? child) {
                            return AppTextScaling(
                              child: AppUpdateGate(
                                child: SubscriptionRequiredGate(
                                  child: child ?? const SizedBox.shrink(),
                                ),
                              ),
                            );
                          },
                        );
                      },
                ),
          ),
        );
      },
    );
  }
}
