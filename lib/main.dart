import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:proven/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:proven/constants/bottom_nav.dart';
import 'package:proven/features/company/marketPlace/market_page.dart';
import 'package:proven/features/onBoarding/on_boarding.dart';
import 'package:proven/features/splash/splash_screen.dart';
import 'package:proven/features/auth/auth_flow.dart';
import 'package:proven/features/auth/auth_service.dart';
import 'package:proven/features/auth/email_verification_banner.dart';
import 'package:proven/features/auth/role_selection_screen.dart';
import 'package:proven/user_bottom_nav.dart' show BottomNavModel;
import 'package:proven/features/company/company_shell.dart';
import 'package:proven/features/creator/creator_shell.dart';
import 'package:proven/core/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:proven/features/AdminDashboard/admin_dashboard.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:proven/core/theme/theme_cubit.dart';
import 'package:proven/core/theme/app_palette.dart';
import 'package:proven/core/notifications/notification_service.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:proven/core/localization/locale_cubit.dart';
import 'package:proven/l10n/app_localizations.dart';

const String onboardingCompletedKey = 'hasSeenOnboarding';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await Firebase.initializeApp(options: kIsWeb ? webFirebaseOptions : null);

  await NotificationService.initialize();

  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit(prefs)),
        BlocProvider(create: (_) => LocaleCubit(prefs)),
      ],
      child: const MyApp(),
    ),
  );
}

enum _Stage { splash, retry, onboarding, auth, home }

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _currentIndex = 0;
  _Stage _stage = _Stage.splash;

  UserRole? _role;
  SessionInfo? _unfinishedSession;

  final AuthService _authService = AuthService();

  late final List<Widget> _items = [
    MarketPage(),
    const Center(child: Text('Ai Matchmaker')),
    const Center(child: Text('Orders')),
    Center(
      child: ElevatedButton.icon(
        onPressed: _logout,
        icon: const Icon(Icons.logout),
        label: const Text('Logout'),
      ),
    ),
  ];

  Future<void> _logout() async {
    await _authService.logout();

    if (!mounted) return;

    setState(() {
      _currentIndex = 0;
      _role = null;
      _unfinishedSession = null;
      _stage = _Stage.auth;
    });
  }

  // تحديد الشاشة بعد انتهاء الـ Splash
  Future<void> _routeAfterSplash() async {
    try {
      final session = await _authService.currentSession();

      if (!mounted) return;

      if (session == null) {
        final prefs = await SharedPreferences.getInstance();
        final hasSeenOnboarding =
            prefs.getBool(onboardingCompletedKey) ?? false;

        setState(() {
          _stage = hasSeenOnboarding ? _Stage.auth : _Stage.onboarding;
        });

        return;
      }

      setState(() {
        if (!session.profileComplete) {
          _unfinishedSession = session;
          _stage = _Stage.auth;
        } else {
          _role = session.role;
          _currentIndex = 0;
          _stage = _Stage.home;
        }
      });
    } catch (_) {
      if (!mounted) return;

      if (_authService.isSignedIn) {
        setState(() => _stage = _Stage.retry);
      } else {
        final prefs = await SharedPreferences.getInstance();
        final hasSeenOnboarding =
            prefs.getBool(onboardingCompletedKey) ?? false;

        if (!mounted) return;

        setState(() {
          _stage = hasSeenOnboarding ? _Stage.auth : _Stage.onboarding;
        });
      }
    }
  }

  // حفظ انتهاء الـ Onboarding والانتقال للـ Auth
  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(onboardingCompletedKey, true);

    if (!mounted) return;

    setState(() {
      _stage = _Stage.auth;
    });
  }

  // بناء الشاشة الرئيسية حسب نوع الحساب
  // بناء الشاشة الرئيسية حسب نوع الحساب
  Widget _buildHome() {
    switch (_role) {
      case UserRole.admin:
        return AdminDashboard(
          key: const ValueKey('adminHome'),
          onLogout: _logout,
        );

      case UserRole.creator:
        return CreatorShell(
          key: const ValueKey('creatorHome'),
          onLogout: _logout,
        );

      case UserRole.company:
        return CompanyShell(
          key: const ValueKey('companyHome'),
          onLogout: _logout,
        );

      case null:
        return Scaffold(
          body: Center(
            child: Text(
              AppLocalizations.of(context)?.invalidUserRole ??
                  'Invalid user role',
            ),
          ),
        );
    }
  }

  // ignore: unused_element
  Widget _userHome() {
    return Scaffold(
      key: const ValueKey('home'),
      body: Column(
        children: [
          if (!_authService.isEmailVerified)
            SafeArea(
              bottom: false,
              child: EmailVerificationBanner(
                authService: _authService,
                onVerified: () => setState(() {}),
              ),
            ),
          Expanded(child: _items[_currentIndex]),
        ],
      ),
      bottomNavigationBar: FixedBottomNavBar(
        items: BottomNavModel.userBottomNavItems ?? const <BottomNavModel>[],
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }

  // تحديد الشاشة الحالية
  Widget _buildStage() {
    switch (_stage) {
      case _Stage.splash:
        return SplashScreen(
          key: const ValueKey('splash'),
          onFinished: _routeAfterSplash,
        );

      case _Stage.retry:
        final l10n = AppLocalizations.of(context)!;
        return Scaffold(
          key: const ValueKey('retry'),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 56),
                  const SizedBox(height: 16),
                  Text(l10n.accountLoadError, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _stage = _Stage.splash);
                    },
                    child: Text(l10n.tryAgain),
                  ),
                  TextButton(onPressed: _logout, child: Text(l10n.logOut)),
                ],
              ),
            ),
          ),
        );

      case _Stage.onboarding:
        return OnboardingScreen(
          key: const ValueKey('onboarding'),
          onFinished: _finishOnboarding,
        );

      case _Stage.auth:
        return AuthFlow(
          key: const ValueKey('auth'),
          authService: _authService,
          initialSession: _unfinishedSession,
          onFinished: (role) {
            setState(() {
              _role = role;
              _currentIndex = 0;
              _unfinishedSession = null;
              _stage = _Stage.home;
            });
          },
        );

      case _Stage.home:
        return _buildHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) => BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Proven',
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          builder: (context, child) {
            final isDark = Theme.of(context).brightness == Brightness.dark;

            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                systemNavigationBarColor: context.palette.bg,
                systemNavigationBarIconBrightness: isDark
                    ? Brightness.light
                    : Brightness.dark,
                systemNavigationBarDividerColor: Colors.transparent,
                systemNavigationBarContrastEnforced: false,
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: isDark
                    ? Brightness.light
                    : Brightness.dark,
                statusBarBrightness: isDark
                    ? Brightness.dark
                    : Brightness.light,
              ),
              child: child!,
            );
          },
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            child: _buildStage(),
          ),
        ),
      ),
    );
  }
}

class NotificationTestScreen extends StatelessWidget {
  const NotificationTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Test')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            NotificationService.showNotification(
              id: 1,
              title: 'Welcome to Proven!',
              body: 'Notifications are working successfully.',
            );
          },
          child: const Text('Test Notification'),
        ),
      ),
    );
  }
}
