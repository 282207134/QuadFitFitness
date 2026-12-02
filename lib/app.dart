import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/data.dart';
import 'core/routes.dart';
import 'core/ui.dart';
import 'features/dashboard.dart';
import 'features/entry.dart';
import 'features/more.dart';
import 'features/workouts.dart';

class QuadFitApp extends StatefulWidget {
  const QuadFitApp({super.key, this.initialPage, this.preview = false});
  final QuadPage? initialPage;
  final bool preview;

  @override
  State<QuadFitApp> createState() => _QuadFitAppState();
}

class _QuadFitAppState extends State<QuadFitApp> {
  final data = QuadData();
  static const captureEnabled =
      kDebugMode && bool.fromEnvironment('QUADFIT_CAPTURE');
  late final launchRoute =
      WidgetsBinding.instance.platformDispatcher.defaultRouteName;
  late final capture = captureEnabled && launchRoute.startsWith('/preview/');
  late final launchPage =
      widget.initialPage ??
      (capture ? parse('/${launchRoute.split('/').last}') : QuadPage.splash);

  @override
  void initState() {
    super.initState();
    if (capture) {
      WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) {
        debugPrint('QuadFit preview ready: ${launchPage.name}');
      });
    }
  }

  @override
  void dispose() {
    data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bars = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: canvas,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: bars,
      child: MaterialApp(
        title: 'QuadFit Fitness',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          colorScheme: const ColorScheme.dark(
            primary: cyan,
            secondary: cyan,
            surface: panel,
            onPrimary: Colors.white,
            onSurface: Colors.white,
          ),
          fontFamily: 'Open Sans',
          scaffoldBackgroundColor: canvas,
          textButtonTheme: const TextButtonThemeData(
            style: ButtonStyle(foregroundColor: WidgetStatePropertyAll(cyan)),
          ),
          useMaterial3: true,
        ),
        initialRoute: launchPage.route,
        onGenerateInitialRoutes: (_) => [
          route(
            RouteSettings(name: launchPage.route),
            widget.preview || capture,
          ),
        ],
        onGenerateRoute: (settings) => route(settings, false),
        builder: (context, child) => ColoredBox(
          color: canvas,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  QuadPage parse(String? route) => QuadPage.values.firstWhere(
    (page) => page.route == route,
    orElse: () => QuadPage.splash,
  );

  MaterialPageRoute<dynamic> route(RouteSettings settings, bool preview) =>
      MaterialPageRoute<dynamic>(
        settings: settings,
        builder: (_) =>
            buildPage(parse(settings.name), settings.arguments, preview),
      );

  Widget buildPage(QuadPage page, Object? arguments, bool preview) {
    final workout = arguments is Workout ? arguments : stability;
    final (playerWorkout, exercise) = arguments is (Workout, int)
        ? arguments
        : (stability, 0);
    return switch (page) {
      QuadPage.splash => SplashPage(preview: preview),
      QuadPage.introOne => const IntroPage(0),
      QuadPage.introTwo => const IntroPage(1),
      QuadPage.introThree => const IntroPage(2),
      QuadPage.login => CredentialsPage(CredentialsKind.login, data),
      QuadPage.account => CredentialsPage(
        CredentialsKind.account,
        data,
        preview: preview,
      ),
      QuadPage.personal => PersonalPage(data),
      QuadPage.goal => const GoalPage(),
      QuadPage.otp => const OtpPage(),
      QuadPage.forgot => CredentialsPage(CredentialsKind.forgot, data),
      QuadPage.email => const ResultPage(ResultKind.email),
      QuadPage.password => CredentialsPage(CredentialsKind.password, data),
      QuadPage.home => DashboardPage(data, 0),
      QuadPage.workout => ProgramPage(workout),
      QuadPage.schedule => SchedulePage(workout, data, preview: preview),
      QuadPage.training => DashboardPage(data, 2),
      QuadPage.start => PlayerPage(
        playerWorkout,
        data,
        initialExercise: exercise,
        preview: preview,
      ),
      QuadPage.profile => DashboardPage(data, 3),
      QuadPage.birth => PersonalPage(data, previewPicker: PickerKind.birth),
      QuadPage.gender => PersonalPage(data, previewPicker: PickerKind.gender),
      QuadPage.weight => PersonalPage(data, previewPicker: PickerKind.weight),
      QuadPage.height => PersonalPage(data, previewPicker: PickerKind.height),
      QuadPage.membership => MembershipPage(data),
      QuadPage.error => const ResultPage(ResultKind.error),
      QuadPage.success => const ResultPage(ResultKind.success),
      QuadPage.settings => SettingsPage(
        data,
        editOnOpen: arguments == 'profile',
      ),
      QuadPage.discover => DashboardPage(data, 1),
      QuadPage.notifications => NotificationsPage(data),
      QuadPage.notice => NotificationsPage(data, previewNotice: true),
      QuadPage.play => PlayerPage(
        playerWorkout,
        data,
        initialExercise: exercise,
        started: true,
        preview: preview,
      ),
    };
  }
}
