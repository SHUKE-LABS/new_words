import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:new_words/app_config.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/user.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/user_session.dart'; // Import UserSession
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/common/constants/language_constants.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/features/settings/presentation/language_selection_dialog.dart';
import 'package:new_words/features/settings/presentation/tts_voice_selection_dialog.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/apple_auth_service.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/subscription_provider.dart';
import 'package:new_words/common/constants/routes.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static const routeName = '/settings'; // Example route name

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsServiceV2 _settingsService = locator<SettingsServiceV2>();
  final TtsService _ttsService = locator<TtsService>();
  late final GoogleAuthService _googleAuthService =
      locator.isRegistered<GoogleAuthService>()
      ? locator<GoogleAuthService>()
      : GoogleAuthService();
  late final AppleAuthService _appleAuthService =
      locator.isRegistered<AppleAuthService>()
      ? locator<AppleAuthService>()
      : AppleAuthService();
  List<Language> _availableLanguages = [];
  bool _isLoadingLanguages = true;
  User? _currentUser;
  bool _profileLoadStarted = false;
  bool _isSendingVerificationEmail = false;
  String? _googleIdToken;
  bool _isGoogleSigningIn = false;
  AppleAuthCredential? _appleCredential;
  bool _isAppleSigningIn = false;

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
    if (authProvider.isAuthenticated && !_profileLoadStarted) {
      _profileLoadStarted = true;
      _loadCurrentUser();
    }
  }

  Future<void> _loadCurrentUser() async {
    try {
      final user = await locator<AccountServiceV2>().getMyProfile();
      if (!mounted) return;
      setState(() => _currentUser = user);
    } catch (error) {
      debugPrint('Failed to load current user profile: $error');
      if (mounted) {
        // Let a later Settings mount or dependency change retry a transient
        // profile failure instead of hiding the verification row forever.
        setState(() => _profileLoadStarted = false);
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
      final message = error is ServiceException
          ? error.message
          : error.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context)!.verificationEmailSendFailed} $message',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSendingVerificationEmail = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isGoogleSigningIn) return;
    final localizations = AppLocalizations.of(context)!;
    if (!_googleAuthService.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.googleSignInUnavailable)),
      );
      return;
    }
    setState(() => _isGoogleSigningIn = true);
    try {
      final idToken = await _googleAuthService.signInWithButton();
      if (!mounted) return;
      if (idToken == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizations.googleSignInCanceled)),
        );
        return;
      }
      setState(() {
        _googleIdToken = idToken;
        _appleCredential = null;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizations.googleSignInFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _isGoogleSigningIn = false);
    }
  }

  Future<void> _signInWithApple() async {
    if (_isAppleSigningIn) return;
    final localizations = AppLocalizations.of(context)!;
    if (!_appleAuthService.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.appleSignInUnavailable)),
      );
      return;
    }
    setState(() => _isAppleSigningIn = true);
    try {
      final credential = await _appleAuthService.signInWithButton();
      if (!mounted) return;
      if (credential == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizations.appleSignInCanceled)),
        );
      } else {
        setState(() {
          _appleCredential = credential;
          _googleIdToken = null;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizations.appleSignInFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _isAppleSigningIn = false);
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

  ButtonStyle _dialogFilledButtonStyle(
    BuildContext context, {
    Color? backgroundColor,
  }) {
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final background = backgroundColor ?? colors.accent;
    final textTheme = Theme.of(context).textTheme;

    return ElevatedButton.styleFrom(
      backgroundColor: background,
      foregroundColor: colors.surface,
      disabledBackgroundColor: background.withValues(alpha: 0.45),
      disabledForegroundColor: colors.surface,
      textStyle: textTheme.labelLarge?.copyWith(
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w800,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      shape: RoundedRectangleBorder(borderRadius: radii.pill),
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

  Future<void> _showDeleteAccountConfirmation(BuildContext context) async {
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final theme = Theme.of(context);
    _googleIdToken = null;
    _appleCredential = null;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: colors.ink.withValues(alpha: 0.28),
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 18,
        shape: RoundedRectangleBorder(borderRadius: radii.dialog),
        titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        title: _dialogTitle(
          context,
          title: localizations.deleteAccount,
          icon: Icons.delete_forever,
          iconColor: colors.danger,
        ),
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizations.deleteAccountWarning,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Text(
                localizations.deleteAccountDataList,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text('• ${localizations.deleteAccountData}'),
              Text('• ${localizations.deleteSettingsData}'),
              Text('• ${localizations.deleteVocabularyData}'),
              Text('• ${localizations.deleteStoriesData}'),
              Text('• ${localizations.deleteLearningProgressData}'),
              const SizedBox(height: 16),
              Text(
                localizations.deleteAccountFinalWarning,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.danger,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_googleAuthService.isAvailable) ...[
                const SizedBox(height: 16),
                Text(
                  localizations.googleReauthOptional,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                if (kIsWeb)
                  _googleAuthService.buildWebSignInButton(
                    onIdToken: (idToken) {
                      if (mounted) setState(() => _googleIdToken = idToken);
                    },
                  )
                else
                  OutlinedButton(
                    onPressed: _signInWithGoogle,
                    child: Text(localizations.signInWithGoogleAgain),
                  ),
                if (_googleIdToken != null) ...[
                  const SizedBox(height: 6),
                  Text(localizations.googleSignInComplete),
                ],
              ],
              if (_appleAuthService.isAvailable) ...[
                if (_googleAuthService.isAvailable) const SizedBox(height: 16),
                Text(
                  localizations.appleReauthOptional,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SignInWithAppleButton(
                    onPressed: _isAppleSigningIn ? null : _signInWithApple,
                    text: localizations.signInWithAppleAgain,
                    iconAlignment: SignInWithAppleIconAlignment.left,
                  ),
                ),
                if (_appleCredential != null) ...[
                  const SizedBox(height: 6),
                  Text(localizations.appleSignInComplete),
                ],
              ],
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: _dialogGhostButtonStyle(context),
                  child: Text(localizations.cancelButton),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: _dialogFilledButtonStyle(
                    context,
                    backgroundColor: colors.danger,
                  ),
                  child: Text(localizations.deleteAccountConfirm),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await _deleteAccount(context);
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final accountService = locator<AccountServiceV2>();

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: colors.ink.withValues(alpha: 0.28),
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 18,
        shape: RoundedRectangleBorder(
          borderRadius: context.newWordsRadii.dialog,
        ),
        titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        title: _dialogTitle(
          context,
          title: localizations.deleteAccount,
          icon: Icons.delete_forever,
          iconColor: colors.danger,
        ),
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: colors.accent, strokeWidth: 2.5),
            const SizedBox(width: 16),
            Text(localizations.deletingAccount),
          ],
        ),
      ),
    );

    try {
      await accountService.deleteAccount(
        idToken: _appleCredential?.identityToken ?? _googleIdToken,
      );

      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading dialog

        // Clear local data and logout
        await authProvider.logout();

        if (!context.mounted) return;

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.accountDeletedSuccessfully),
            backgroundColor: colors.accent,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading dialog

        final message = e is ServiceException ? e.message : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${localizations.accountDeletionFailed}: $message'),
            backgroundColor: colors.danger,
          ),
        );
      }
    }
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
                    subtitle: (subscription?.hasPremiumFeatures ?? false)
                        ? localizations.subscriptionPremiumPlan
                        : localizations.subscriptionFreePlan,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(Routes.subscriptionPaywall),
                  ),
                ],
              ),
              _SettingsCard(
                children: [
                  _SettingsTile(
                    icon: Icons.exit_to_app,
                    title: localizations.logoutButton,
                    dangerous: true,
                    onTap: () => _logout(context),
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
              _SettingsCard(
                children: [
                  _SettingsTile(
                    icon: Icons.privacy_tip_outlined,
                    title: localizations.privacyPolicy,
                    subtitle: localizations.privacyPolicySubtitle,
                    trailingIcon: Icons.open_in_new,
                    onTap: () =>
                        Navigator.of(context).pushNamed('/privacy-policy'),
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
    this.trailingIcon,
    this.onTap,
    this.dangerous = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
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
            ),
      trailing: trailingIcon == null
          ? null
          : Icon(trailingIcon, color: dangerous ? colors.danger : colors.muted),
      onTap: onTap,
    );
  }
}
