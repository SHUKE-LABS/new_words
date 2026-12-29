import 'package:flutter/material.dart';
import 'package:new_words/app_config.dart';
import 'package:new_words/common/navigation/app_navigator.dart';
import 'package:new_words/common/widgets/download_qr.dart';
import 'package:new_words/common/widgets/store_badges.dart';
import 'package:new_words/entities/user.dart';
import 'package:new_words/entities/subscription_tier.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/user_session.dart'; // Import UserSession
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/services/session_expiry_notifier.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/common/constants/language_constants.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/features/legal/presentation/open_legal_link.dart';
import 'package:new_words/features/settings/presentation/delete_account_confirmation.dart';
import 'package:new_words/features/settings/presentation/language_selection_dialog.dart';
import 'package:new_words/features/settings/presentation/set_password_screen.dart';
import 'package:new_words/features/settings/presentation/tts_voice_selection_dialog.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/subscription_provider.dart';
import 'package:new_words/common/constants/routes.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/error_text.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.platform = PlatformInfo.current,
    this.legalLinkLauncher = const UrlLauncherLegalLinkLauncher(),
  });

  final PlatformInfo platform;
  final LegalLinkLauncher legalLinkLauncher;

  static const routeName = '/settings'; // Example route name

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsServiceV2 _settingsService = locator<SettingsServiceV2>();
  final TtsService _ttsService = locator<TtsService>();
  List<Language> _availableLanguages = [];
  bool _isLoadingLanguages = true;
  User? _currentUser;
  String? _profileLoadToken;
  bool _profileLoadStarted = false;
  bool _isSendingVerificationEmail = false;
  bool _isSigningOutEverywhere = false;

  /// The voices installed for the learning language, and which one is in use.
  /// A null [_selectedVoice] with voices present means automatic.
  List<TtsVoice> _voices = [];
  TtsVoice? _selectedVoice;
  bool _isLoadingVoices = true;

  /// Invalidates in-flight voice loads: every [_loadVoices] call bumps it, so a
  /// slower load for the previous learning language cannot land on top of the
  /// newer one's result.
  int _voiceLoadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _loadLanguages();
    _loadVoices();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authProvider = Provider.of<AuthProvider>(context);
    final token = authProvider.token;
    if (authProvider.isLoading ||
        !authProvider.isAuthenticated ||
        token == null ||
        token.isEmpty) {
      _currentUser = null;
      _profileLoadToken = null;
      _profileLoadStarted = false;
      return;
    }

    if (_profileLoadToken == token && _profileLoadStarted) return;

    _currentUser = null;
    _profileLoadToken = token;
    _profileLoadStarted = true;
    _loadCurrentUser(token);
  }

  Future<void> _loadCurrentUser(String token) async {
    try {
      final user = await locator<AccountServiceV2>().getMyProfile();
      if (!mounted || token != _profileLoadToken) return;
      setState(() => _currentUser = user);
    } catch (error) {
      debugPrint('Failed to load current user profile: $error');
      if (mounted && token == _profileLoadToken) {
        // Let a later Settings dependency change retry a transient profile
        // failure instead of hiding the card forever.
        setState(() {
          _currentUser = null;
          _profileLoadStarted = false;
        });
      }
    }
  }

  Future<void> _sendVerificationEmail() async {
    if (_isSendingVerificationEmail) return;
    setState(() => _isSendingVerificationEmail = true);
    try {
      await locator<AccountServiceV2>().sendVerificationEmail();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.verificationEmailSent),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${localizations.verificationEmailSendFailed} '
            '${errorText(localizations, error)}',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSendingVerificationEmail = false);
    }
  }

  /// Reads the voice inventory for the current learning language.
  ///
  /// Called again after the learning language changes, because the inventory
  /// and the remembered choice are both per-language: a voice remembered for
  /// the previous language resolves to automatic here rather than being shown
  /// as a selection that will not be honoured.
  Future<void> _loadVoices() async {
    final generation = ++_voiceLoadGeneration;
    final language = UserSession().currentLearningLanguage;
    if (language == null || !_ttsService.isSupported) {
      if (_isStaleVoiceLoad(generation)) return;
      setState(() {
        _voices = [];
        _selectedVoice = null;
        _isLoadingVoices = false;
      });
      return;
    }

    List<TtsVoice> voices;
    TtsVoice? selected;
    try {
      voices = await _ttsService.voicesForLanguage(language);
      selected = await _ttsService.selectedVoiceFor(language);
    } catch (e) {
      // The service already degrades internally; this is the last resort, so a
      // voice lookup can never take the whole settings screen down.
      debugPrint('Failed to load TTS voices: $e');
      voices = [];
      selected = null;
    }

    if (_isStaleVoiceLoad(generation)) return;
    setState(() {
      _voices = voices;
      _selectedVoice = selected;
      _isLoadingVoices = false;
    });
  }

  /// True when this load was superseded by a newer one, or the screen is gone.
  ///
  /// Checked immediately before every state update: two loads for different
  /// learning languages can be in flight at once, and they need not finish in
  /// the order they started.
  bool _isStaleVoiceLoad(int generation) =>
      !mounted || generation != _voiceLoadGeneration;

  Future<void> _showVoiceSelectionDialog(BuildContext context) async {
    final language = UserSession().currentLearningLanguage;
    if (language == null) return;

    final choice = await TtsVoiceSelectionDialog.show(
      context,
      voices: _voices,
      selected: _selectedVoice,
    );
    // Dismissed without choosing: leave the current selection alone.
    if (choice == null) return;

    await _ttsService.selectVoice(choice.voice, languageCode: language);
    if (!mounted) return;
    setState(() => _selectedVoice = choice.voice);
  }

  Future<void> _loadLanguages() async {
    try {
      final languages = await _settingsService.getSupportedLanguages();
      if (!mounted) return;
      if (languages.isNotEmpty) {
        setState(() {
          _availableLanguages = languages;
          _isLoadingLanguages = false;
        });
      } else {
        _useFallbackLanguages();
      }
    } catch (e) {
      debugPrint('Failed to load languages from API: $e');
      _useFallbackLanguages();
    }
  }

  void _useFallbackLanguages() {
    if (!mounted) return;
    setState(() {
      _availableLanguages = LanguageConstants.supportedLanguages;
      _isLoadingLanguages = false;
    });
  }

  String _getLanguageName(
    String? languageCode,
    AppLocalizations localizations,
  ) {
    if (languageCode == null) return localizations.notSet;

    try {
      final language = _availableLanguages.firstWhere(
        (lang) => lang.code == languageCode,
      );
      return language.name;
    } catch (e) {
      // If not found in available languages, return the code
      return languageCode;
    }
  }

  String _getUILanguageName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'zh':
        return '中文';
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      case 'de':
        return 'Deutsch';
      case 'ja':
        return '日本語';
      case 'ko':
        return '한국어';
      default:
        return languageCode;
    }
  }

  String _getThemeModeName(ThemeMode mode, AppLocalizations localizations) {
    switch (mode) {
      case ThemeMode.system:
        return localizations.themeModeSystem;
      case ThemeMode.light:
        return localizations.themeModeLight;
      case ThemeMode.dark:
        return localizations.themeModeDark;
    }
  }

  String _subscriptionLabel(
    SubscriptionProvider? subscription,
    AppLocalizations localizations,
  ) {
    final status = subscription?.subscriptionStatus;
    if (status == null || !status.isPremium) {
      return localizations.subscriptionFreePlan;
    }
    return switch (status.premiumPeriod) {
      SubscriptionTier.monthly => localizations.subscriptionPremiumMonthly,
      SubscriptionTier.yearly => localizations.subscriptionPremiumYearly,
      _ => localizations.subscriptionPremiumPlan,
    };
  }

  Widget _dialogTitle(
    BuildContext context, {
    required String title,
    required IconData icon,
    Color? iconColor,
  }) {
    final colors = context.newWordsPalette;
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, color: iconColor ?? colors.accent, size: 24),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.ink,
              fontFamily: 'Baloo 2',
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  ButtonStyle _dialogGhostButtonStyle(BuildContext context, {Color? color}) {
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final buttonColor = color ?? colors.accent;
    final textTheme = Theme.of(context).textTheme;

    return TextButton.styleFrom(
      foregroundColor: buttonColor,
      textStyle: textTheme.labelLarge?.copyWith(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w800,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      shape: RoundedRectangleBorder(
        borderRadius: radii.pill,
        side: BorderSide(color: buttonColor, width: 2),
      ),
    );
  }

  Future<void> _showUILanguageSelectionDialog(BuildContext context) async {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final theme = Theme.of(context);

    await showDialog<void>(
      context: context,
      barrierColor: colors.ink.withValues(alpha: 0.28),
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 18,
        shape: RoundedRectangleBorder(borderRadius: radii.dialog),
        titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        title: _dialogTitle(
          context,
          title: localizations.uiLanguage,
          icon: Icons.translate,
        ),
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 420,
            maxHeight: MediaQuery.sizeOf(context).height * 0.6,
          ),
          child: SingleChildScrollView(
            child: RadioGroup<String>(
              groupValue: localeProvider.isAutoDetectMode
                  ? 'auto'
                  : localeProvider.currentLanguageCode,
              onChanged: (value) async {
                if (value == 'auto') {
                  await localeProvider.resetToAutoDetect();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(localizations.languageResetToAutoDetect),
                        backgroundColor: colors.ink,
                      ),
                    );
                  }
                } else if (value != null) {
                  localeProvider.changeLocale(Locale(value, ''));
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        localizations.uiLanguageUpdatedSuccessfully,
                      ),
                      backgroundColor: colors.accent,
                    ),
                  );
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Auto Detection option
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    selected:
                        (localeProvider.isAutoDetectMode
                            ? 'auto'
                            : localeProvider.currentLanguageCode) ==
                        'auto',
                    selectedTileColor: colors.accentSoft,
                    shape: RoundedRectangleBorder(borderRadius: radii.input),
                    title: Text(
                      localizations.autoDetection,
                      style: theme.textTheme.bodyMedium,
                    ),
                    leading: Radio<String>(
                      value: 'auto',
                      activeColor: colors.accent,
                    ),
                  ),
                  Divider(color: colors.line),
                  // Manual language selection options
                  ...LocaleProvider.supportedLocales.map((locale) {
                    final isSelected =
                        (localeProvider.isAutoDetectMode
                            ? 'auto'
                            : localeProvider.currentLanguageCode) ==
                        locale.languageCode;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      selected: isSelected,
                      selectedTileColor: colors.accentSoft,
                      shape: RoundedRectangleBorder(borderRadius: radii.input),
                      title: Text(
                        _getUILanguageName(locale.languageCode),
                        style: theme.textTheme.bodyMedium,
                      ),
                      leading: Radio<String>(
                        value: locale.languageCode,
                        activeColor: colors.accent,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: _dialogGhostButtonStyle(context),
            child: Text(localizations.cancelButton),
          ),
        ],
      ),
    );
  }

  Future<void> _showThemeModeSelectionDialog(BuildContext context) async {
    final themeModeProvider = Provider.of<ThemeModeProvider>(
      context,
      listen: false,
    );
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final theme = Theme.of(context);

    Future<void> selectThemeMode(ThemeMode mode) async {
      await themeModeProvider.setThemeMode(mode);
      if (context.mounted) Navigator.of(context).pop();
    }

    await showDialog<void>(
      context: context,
      barrierColor: colors.ink.withValues(alpha: 0.28),
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 18,
        shape: RoundedRectangleBorder(borderRadius: radii.dialog),
        titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        title: _dialogTitle(
          context,
          title: localizations.themeMode,
          icon: Icons.brightness_6_outlined,
        ),
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: RadioGroup<ThemeMode>(
            groupValue: themeModeProvider.themeMode,
            onChanged: (value) async {
              if (value != null) await selectThemeMode(value);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final mode in const [
                  ThemeMode.system,
                  ThemeMode.light,
                  ThemeMode.dark,
                ])
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    selected: themeModeProvider.themeMode == mode,
                    selectedTileColor: colors.accentSoft,
                    shape: RoundedRectangleBorder(borderRadius: radii.input),
                    title: Text(
                      _getThemeModeName(mode, localizations),
                      style: theme.textTheme.bodyMedium,
                    ),
                    leading: Radio<ThemeMode>(
                      value: mode,
                      activeColor: colors.accent,
                    ),
                    onTap: () => selectThemeMode(mode),
                  ),
              ],
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: _dialogGhostButtonStyle(context),
            child: Text(localizations.cancelButton),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    await authProvider.logout();

    // Data clearing and navigation are handled automatically by:
    // 1. AppStateProvider listening to AuthProvider state changes
    // 2. AuthWrapper handling navigation based on auth state
  }

  Future<void> _signOutEverywhere(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final confirmed = await _confirmSignOutEverywhere(context);
    if (confirmed != true || !mounted || _isSigningOutEverywhere) return;

    // Identifies this session: AuthProvider keeps the token through a refresh.
    // A late answer must not touch a session that started after it.
    final token = auth.token;
    setState(() => _isSigningOutEverywhere = true);
    try {
      await locator<AccountServiceV2>().signOutEverywhere();
      if (auth.token != token) return;
      await auth.logout();
      AppNavigator.popToRoot();
    } catch (error) {
      // On a 401, SessionExpiryInterceptor has already started the sign-out.
      if (!mounted ||
          auth.token != token ||
          locator<SessionExpiryNotifier>().isHandling) {
        return;
      }
      final localizations = AppLocalizations.of(this.context)!;
      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(
          content: Text(
            '${localizations.signOutEverywhereFailed} '
            '${errorText(localizations, error)}',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSigningOutEverywhere = false);
    }
  }

  Future<bool?> _confirmSignOutEverywhere(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;

    return showDialog<bool>(
      context: context,
      barrierColor: colors.ink.withValues(alpha: 0.28),
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 18,
        shape: RoundedRectangleBorder(borderRadius: radii.dialog),
        titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        title: _dialogTitle(
          dialogContext,
          title: localizations.signOutEverywhere,
          icon: Icons.devices,
        ),
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        content: Text(
          localizations.signOutEverywhereMessage,
          style: Theme.of(dialogContext).textTheme.bodyMedium,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: _dialogGhostButtonStyle(dialogContext),
            child: Text(localizations.cancelButton),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: colors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              shape: RoundedRectangleBorder(borderRadius: radii.pill),
            ),
            child: Text(localizations.logoutButton),
          ),
        ],
      ),
    );
  }

  void _openSetPassword(BuildContext context, User user) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SetPasswordScreen(
          email: user.email,
          onHasPassword: () {
            user.hasPassword = true;
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  Future<void> _showDeleteAccountConfirmation(BuildContext context) async {
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: colors.ink.withValues(alpha: 0.28),
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 18,
        shape: RoundedRectangleBorder(borderRadius: radii.dialog),
        titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        title: _dialogTitle(
          dialogContext,
          title: localizations.deleteAccount,
          icon: Icons.delete_forever,
          iconColor: colors.danger,
        ),
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: DeleteAccountConfirmation(
            onCancel: () => Navigator.of(dialogContext).pop(),
            onDeleted: () async {
              await Provider.of<AuthProvider>(context, listen: false).logout();
              if (!context.mounted) return;
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(localizations.accountDeletedSuccessfully),
                  backgroundColor: colors.accent,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _showLanguageSelectionDialog(BuildContext context) async {
    final userSession = UserSession();
    final colors = context.newWordsPalette;
    await showDialog<void>(
      context: context,
      barrierColor: colors.ink.withValues(alpha: 0.28),
      builder: (context) => LanguageSelectionDialog(
        currentNativeLanguage: userSession.nativeLanguage,
        currentLearningLanguage: userSession.currentLearningLanguage,
        onLanguagesSelected: (nativeLanguage, learningLanguage) async {
          final accountService = locator<AccountServiceV2>();
          await accountService.updateUserLanguages(
            nativeLanguage,
            learningLanguage,
          );
          if (context.mounted) {
            final localizations = AppLocalizations.of(context)!;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localizations.languagesUpdatedSuccessfully),
                backgroundColor: colors.accent,
              ),
            );
            // Refresh the UI to show updated language names, and put the
            // voice row back into loading: the inventory is per-language,
            // so it is re-read for the language that was just chosen.
            setState(() => _isLoadingVoices = true);
            await _loadVoices();
          }
        },
      ),
    );
  }

  Future<void> _showGetTheAppSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(sheetContext)!.getTheApp,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              StoreBadges(
                platform: widget.platform,
                linkLauncher: widget.legalLinkLauncher,
              ),
              DownloadQr(platform: widget.platform),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.settingsTitle)),
      body: Consumer3<AuthProvider, LocaleProvider, ThemeModeProvider>(
        // Rebuild when auth or locale changes. The optional subscription
        // lookup keeps this screen usable in focused settings flows/tests
        // that do not build the authenticated app provider tree.
        builder: (context, auth, localeProvider, themeModeProvider, child) {
          final subscription = Provider.of<SubscriptionProvider?>(
            context,
            listen: true,
          );
          // Access UserSession for language settings
          final userSession = UserSession();
          final nativeLang = _isLoadingLanguages
              ? localizations.loading
              : _getLanguageName(userSession.nativeLanguage, localizations);
          final learningLang = _isLoadingLanguages
              ? localizations.loading
              : _getLanguageName(
                  userSession.currentLearningLanguage,
                  localizations,
                );
          final voiceSubtitle = _isLoadingVoices
              ? localizations.loading
              : _voices.isEmpty
              ? localizations.readAloudVoiceUnavailable
              : (_selectedVoice?.name ?? localizations.readAloudVoiceAutomatic);
          final uiLang = localeProvider.isAutoDetectMode
              ? '${localizations.autoDetection} (${_getUILanguageName(localeProvider.currentLanguageCode)})'
              : _getUILanguageName(localeProvider.currentLanguageCode);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: <Widget>[
              if (_currentUser != null && _currentUser!.email.trim().isNotEmpty)
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.account_circle_outlined,
                      title: localizations.accountCardTitle,
                      subtitle: _currentUser!.email,
                      subtitleMaxLines: 2,
                    ),
                  ],
                ),
              _SettingsCard(
                children: [
                  _SettingsTile(
                    icon: Icons.translate,
                    title: localizations.uiLanguage,
                    subtitle: uiLang,
                    trailingIcon: Icons.edit,
                    onTap: () => _showUILanguageSelectionDialog(context),
                  ),
                  _SettingsTile(
                    icon: Icons.brightness_6_outlined,
                    title: localizations.themeMode,
                    subtitle: _getThemeModeName(
                      themeModeProvider.themeMode,
                      localizations,
                    ),
                    trailingIcon: Icons.edit,
                    onTap: () => _showThemeModeSelectionDialog(context),
                  ),
                  _SettingsTile(
                    icon: Icons.language,
                    title: localizations.nativeLanguage,
                    subtitle: nativeLang,
                    trailingIcon: Icons.edit,
                    onTap: _isLoadingLanguages
                        ? null
                        : () => _showLanguageSelectionDialog(context),
                  ),
                  _SettingsTile(
                    icon: Icons.school,
                    title: localizations.learningLanguage,
                    subtitle: learningLang,
                    trailingIcon: Icons.edit,
                    onTap: _isLoadingLanguages
                        ? null
                        : () => _showLanguageSelectionDialog(context),
                  ),
                  _SettingsTile(
                    icon: Icons.record_voice_over,
                    title: localizations.readAloudVoice,
                    subtitle: voiceSubtitle,
                    trailingIcon: Icons.edit,
                    // Disabled while loading, and on a device with no voice
                    // for this language: the subtitle explains why rather
                    // than opening an empty picker.
                    onTap: _isLoadingVoices || _voices.isEmpty
                        ? null
                        : () => _showVoiceSelectionDialog(context),
                  ),
                ],
              ),
              if (_currentUser != null && !_currentUser!.emailVerified)
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.mark_email_unread_outlined,
                      title: localizations.verifyEmail,
                      subtitle: localizations.verifyEmailSubtitle,
                      trailingIcon: _isSendingVerificationEmail
                          ? null
                          : Icons.send,
                      onTap: _isSendingVerificationEmail
                          ? null
                          : _sendVerificationEmail,
                    ),
                  ],
                ),
              _SettingsCard(
                children: [
                  _SettingsTile(
                    icon: Icons.workspace_premium,
                    title: localizations.subscriptionSettingsEntry,
                    subtitle: _subscriptionLabel(subscription, localizations),
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(Routes.subscriptionPaywall),
                  ),
                ],
              ),
              if (StoreBadges.isAvailable(widget.platform))
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.smartphone,
                      title: localizations.getTheApp,
                      onTap: () => _showGetTheAppSheet(context),
                    ),
                  ],
                ),
              _SettingsCard(
                children: [
                  _SettingsTile(
                    icon: Icons.exit_to_app,
                    title: localizations.logoutButton,
                    onTap: () => _logout(context),
                  ),
                  if (auth.isAuthenticated)
                    _SettingsTile(
                      icon: Icons.devices,
                      title: localizations.signOutEverywhere,
                      onTap: _isSigningOutEverywhere
                          ? null
                          : () => _signOutEverywhere(context),
                    ),
                ],
              ),
              _SettingsCard(
                children: [
                  _SettingsTile(
                    icon: Icons.privacy_tip_outlined,
                    title: localizations.privacyPolicy,
                    subtitle: localizations.privacyPolicySubtitle,
                    trailingIcon: Icons.open_in_new,
                    onTap: () => openLegalLink(
                      context,
                      widget.legalLinkLauncher,
                      newWordsPrivacyPolicy,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Center(
                  child: Text(
                    localizations.versionLabel(AppConfig.version),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
              ),
              _SettingsCard(
                children: [
                  if (_currentUser != null && !_currentUser!.hasPassword)
                    _SettingsTile(
                      icon: Icons.password,
                      title: localizations.setPassword,
                      onTap: () => _openSetPassword(context, _currentUser!),
                    ),
                  _SettingsTile(
                    icon: Icons.delete_forever,
                    title: localizations.deleteAccount,
                    subtitle: localizations.deleteAccountSubtitle,
                    dangerous: true,
                    onTap: () => _showDeleteAccountConfirmation(context),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: radii.card,
        border: Border.all(color: colors.line),
        boxShadow: [
          BoxShadow(color: colors.line, offset: const Offset(0, 2)),
          BoxShadow(
            color: colors.cardShadow,
            offset: const Offset(0, 6),
            blurRadius: 14,
          ),
        ],
      ),
      child: Material(
        color: colors.card,
        borderRadius: radii.card,
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var index = 0; index < children.length; index++) ...[
              children[index],
              if (index < children.length - 1)
                Divider(
                  color: colors.line,
                  height: 1,
                  indent: 68,
                  endIndent: 16,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.subtitleMaxLines,
    this.trailingIcon,
    this.onTap,
    this.dangerous = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final int? subtitleMaxLines;
  final IconData? trailingIcon;
  final VoidCallback? onTap;
  final bool dangerous;

  @override
  Widget build(BuildContext context) {
    final colors = context.newWordsPalette;
    final theme = Theme.of(context);
    final isEnabled = onTap != null;
    final titleColor = dangerous
        ? colors.danger
        : isEnabled
        ? colors.ink
        : colors.muted;
    final iconColor = dangerous
        ? colors.danger
        : isEnabled
        ? colors.accent
        : colors.muted;

    return ListTile(
      enabled: isEnabled,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: titleColor,
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.muted,
                fontFamily: 'Nunito',
              ),
              maxLines: subtitleMaxLines,
              overflow: subtitleMaxLines == null ? null : TextOverflow.ellipsis,
              softWrap: true,
            ),
      trailing: trailingIcon == null
          ? null
          : Icon(trailingIcon, color: dangerous ? colors.danger : colors.muted),
      onTap: onTap,
    );
  }
}
