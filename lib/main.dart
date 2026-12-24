import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/services/vocabulary_service_v2.dart'; // Import VocabularyServiceV2
import 'package:new_words/providers/vocabulary_provider.dart'; // Import VocabularyProvider
import 'package:new_words/services/stories_service_v2.dart'; // Import StoriesServiceV2
import 'package:new_words/providers/stories_provider.dart'; // Import StoriesProvider
import 'package:new_words/services/memories_service_v2.dart'; // Import MemoriesServiceV2
import 'package:new_words/providers/memories_provider.dart'; // Import MemoriesProvider
import 'package:new_words/providers/subscription_provider.dart'; // Import SubscriptionProvider
import 'package:new_words/providers/app_state_provider.dart'; // Import AppStateProvider
import 'package:new_words/features/auth/presentation/language_setup_screen.dart';
import 'package:new_words/features/auth/presentation/login_screen.dart';
import 'package:new_words/features/auth/presentation/register_page.dart';
import 'package:new_words/features/main_menu/presentation/main_menu_screen.dart';
import 'package:new_words/features/new_words_list/presentation/new_words_list_screen.dart';
import 'package:new_words/features/settings/presentation/delete_account_screen.dart';
import 'package:new_words/features/legal/presentation/privacy_policy_screen.dart';
import 'package:new_words/features/subscription/presentation/subscription_paywall_screen.dart';
import 'package:new_words/common/constants/routes.dart'; // Updated import
import 'package:new_words/common/navigation/app_navigator.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/dependency_injection.dart' as di;
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/timezone_helper.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:new_words/services/quick_action_coordinator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final quickActions = QuickActionCoordinator();
  unawaited(quickActions.initialize());

  // Configure URL strategy for web
  if (kIsWeb) {
    usePathUrlStrategy();
  }

  await dotenv.load(fileName: ".env");
  // Before any request that depends on the user's calendar day.
  await TimezoneHelper.refreshDeviceTimezone();
  di.init();

  runApp(
    MultiProvider(
      providers: [
        // Create individual providers first
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => ThemeModeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (_) => VocabularyProvider(di.locator<VocabularyServiceV2>()),
        ),
        ChangeNotifierProvider(
          create: (_) => StoriesProvider(di.locator<StoriesServiceV2>()),
        ),
        ChangeNotifierProvider(
          create: (_) => MemoriesProvider(di.locator<MemoriesServiceV2>()),
        ),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        // Create AppStateProvider that manages all other providers
        // Use ChangeNotifierProvider with lazy: false to ensure immediate creation
        ChangeNotifierProvider<AppStateProvider>(
          lazy: false, // Force immediate creation
          create: (context) {
            return AppStateProvider(
              authProvider: Provider.of<AuthProvider>(context, listen: false),
              vocabularyProvider: Provider.of<VocabularyProvider>(
                context,
                listen: false,
              ),
              storiesProvider: Provider.of<StoriesProvider>(
                context,
                listen: false,
              ),
              memoriesProvider: Provider.of<MemoriesProvider>(
                context,
                listen: false,
              ),
              subscriptionProvider: Provider.of<SubscriptionProvider>(
                context,
                listen: false,
              ),
              localeProvider: Provider.of<LocaleProvider>(
                context,
                listen: false,
              ),
            );
          },
        ),
      ],
      child: MyApp(quickActions: quickActions),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.quickActions});

  final QuickActionCoordinator? quickActions;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final QuickActionCoordinator _quickActionCoordinator =
      widget.quickActions ?? QuickActionCoordinator();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Initialize locale after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final localeProvider = Provider.of<LocaleProvider>(
        context,
        listen: false,
      );
      final themeModeProvider = Provider.of<ThemeModeProvider>(
        context,
        listen: false,
      );
      unawaited(localeProvider.initializeLocale());
      unawaited(themeModeProvider.initializeThemeMode());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    unawaited(_reloadStaleMemories());
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) return;
    final subscription = Provider.of<SubscriptionProvider>(
      context,
      listen: false,
    );
    unawaited(subscription.refreshEntitlements());
  }

  /// The user may have travelled, so the timezone comes first. It is read when
  /// signed out too, because a login does not read it.
  Future<void> _reloadStaleMemories() async {
    await TimezoneHelper.refreshDeviceTimezone();
    if (!mounted) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) return;
    final memories = Provider.of<MemoriesProvider>(context, listen: false);
    await memories.reloadStale();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LocaleProvider, ThemeModeProvider>(
      builder: (context, localeProvider, themeModeProvider, child) {
        return MaterialApp(
          // Lets session expiry unwind pushed routes from outside the tree.
          navigatorKey: AppNavigator.key,
          title: 'New Words',
          theme: newWordsLightTheme(),
          darkTheme: newWordsDarkTheme(),
          themeMode: themeModeProvider.themeMode,
          locale: localeProvider.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: LocaleProvider.supportedLocales,
          builder: (context, child) {
            return _QuickActionsHost(
              coordinator: _quickActionCoordinator,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: AuthWrapper(
            quickActionCoordinator: _quickActionCoordinator,
          ), // Use AuthWrapper for initial screen decision
          routes: {
            // Define routes for explicit navigation
            Routes.login: (context) => const LoginScreen(),
            Routes.register: (context) => const RegisterPage(),
            Routes.newWordsList: (context) => const NewWordsListScreen(),
            Routes.deleteAccount: (context) => const DeleteAccountScreen(),
            Routes.privacyPolicy: (context) => const PrivacyPolicyScreen(),
            Routes.subscriptionPaywall: (context) =>
                const SubscriptionPaywallScreen(),
            // AuthWrapper handles MainMenuScreen navigation based on auth state
            // WordDetailScreen requires arguments, so it's handled via Navigator.pushNamed with arguments
          },
          onGenerateRoute: (settings) {
            // Handle web deep links and route generation
            switch (settings.name) {
              case Routes.deleteAccount:
                return MaterialPageRoute(
                  builder: (context) => const DeleteAccountScreen(),
                  settings: settings,
                );
              case Routes.privacyPolicy:
                return MaterialPageRoute(
                  builder: (context) => const PrivacyPolicyScreen(),
                  settings: settings,
                );
              case Routes.subscriptionPaywall:
                return MaterialPageRoute(
                  builder: (context) => const SubscriptionPaywallScreen(),
                  settings: settings,
                );
              case Routes.login:
                return MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                  settings: settings,
                );
              case Routes.register:
                return MaterialPageRoute(
                  builder: (context) => const RegisterPage(),
                  settings: settings,
                );
              default:
                // Handle unknown routes gracefully for web
                if (kIsWeb) {
                  return MaterialPageRoute(
                    builder: (context) => AuthWrapper(
                      quickActionCoordinator: _quickActionCoordinator,
                    ),
                    settings: settings,
                  );
                }
                return null;
            }
          },
        );
      },
    );
  }
}

/// Places the native quick-action lifecycle below MaterialApp's
/// [Localizations] while keeping the coordinator shared with MainMenuScreen.
class _QuickActionsHost extends StatefulWidget {
  const _QuickActionsHost({required this.coordinator, required this.child});

  final QuickActionCoordinator coordinator;
  final Widget child;

  @override
  State<_QuickActionsHost> createState() => _QuickActionsHostState();
}

class _QuickActionsHostState extends State<_QuickActionsHost> {
  AuthProvider? _authProvider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!identical(_authProvider, authProvider)) {
      _authProvider?.removeListener(_syncAuthState);
      _authProvider = authProvider;
      _authProvider!.addListener(_syncAuthState);
    }

    _syncAuthState();
    final localizations = AppLocalizations.of(context);
    if (localizations != null) {
      unawaited(
        widget.coordinator.initialize(localizations.quickAddWordAction),
      );
    }
  }

  void _syncAuthState() {
    final authProvider = _authProvider;
    if (authProvider == null) return;

    widget.coordinator.updateAuthState(
      initialized: authProvider.isInitialized,
      authenticated: authProvider.isAuthenticated,
    );
  }

  @override
  void dispose() {
    _authProvider?.removeListener(_syncAuthState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// AuthWrapper decides the initial screen based on authentication state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({
    super.key,
    this.authenticatedBuilder,
    this.quickActionCoordinator,
  });

  /// Builds the authenticated shell. Defaults to [MainMenuScreen]; tests pass
  /// a light widget so this branching and the route stack can be exercised
  /// without standing up the whole main-menu provider tree.
  final WidgetBuilder? authenticatedBuilder;
  final QuickActionCoordinator? quickActionCoordinator;

  @override
  Widget build(BuildContext context) {
    // Listen to AuthProvider changes
    final auth = Provider.of<AuthProvider>(context);

    // If AuthProvider is still initializing, show a loading screen
    if (!auth.isInitialized) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Hedgehog(pose: HedgehogPose.idle, size: 120),
              SizedBox(height: 16),
              CircularProgressIndicator(key: Key('auth_init_loading')),
            ],
          ),
        ),
      );
    }

    // Once initialized, show MainMenuScreen if authenticated, otherwise LoginScreen
    if (auth.isAuthenticated) {
      if (auth.needsLanguageSetup) return const LanguageSetupScreen();
      return authenticatedBuilder?.call(context) ??
          MainMenuScreen(quickActionCoordinator: quickActionCoordinator);
    } else {
      return const LoginScreen();
    }
  }
}
