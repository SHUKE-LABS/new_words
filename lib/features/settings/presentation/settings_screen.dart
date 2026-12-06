import 'package:flutter/material.dart';
import 'package:new_words/app_config.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/user_session.dart'; // Import UserSession
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/common/constants/language_constants.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/features/settings/presentation/language_selection_dialog.dart';
import 'package:new_words/features/settings/presentation/tts_voice_selection_dialog.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/subscription_provider.dart';
import 'package:new_words/common/constants/routes.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static const routeName = '/settings'; // Example route name

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsServiceV2 _settingsService = locator<SettingsServiceV2>();
  final TtsService _ttsService = locator<TtsService>();
  List<Language> _availableLanguages = [];
  bool _isLoadingLanguages = true;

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

  Future<void> _showUILanguageSelectionDialog(BuildContext context) async {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;

    await showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(localizations.uiLanguage),
            content: RadioGroup<String>(
              groupValue:
                  localeProvider.isAutoDetectMode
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
                    title: Text(localizations.autoDetection),
                    leading: const Radio<String>(value: 'auto'),
                  ),
                  const Divider(),
                  // Manual language selection options
                  ...LocaleProvider.supportedLocales.map((locale) {
                    return ListTile(
                      title: Text(_getUILanguageName(locale.languageCode)),
                      leading: Radio<String>(value: locale.languageCode),
                    );
                  }),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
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

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Text(localizations.deleteAccount),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(localizations.deleteAccountWarning),
                const SizedBox(height: 16),
                Text(
                  localizations.deleteAccountDataList,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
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
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.danger,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(localizations.cancelButton),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                ),
                child: Text(localizations.deleteAccountConfirm),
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
      builder:
          (context) => AlertDialog(
            content: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 16),
                Text(localizations.deletingAccount),
              ],
            ),
          ),
    );

    try {
      await accountService.deleteAccount();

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

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${localizations.accountDeletionFailed}: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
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
      builder:
          (context) => LanguageSelectionDialog(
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
      body: Consumer2<AuthProvider, LocaleProvider>(
        // Rebuild when auth or locale changes. The optional subscription
        // lookup keeps this screen usable in focused settings flows/tests
        // that do not build the authenticated app provider tree.
        builder: (context, auth, localeProvider, child) {
          final subscription = Provider.of<SubscriptionProvider?>(
            context,
            listen: true,
          );
          // Access UserSession for language settings
          final userSession = UserSession();
          final nativeLang =
              _isLoadingLanguages
                  ? localizations.loading
                  : _getLanguageName(userSession.nativeLanguage, localizations);
          final learningLang =
              _isLoadingLanguages
                  ? localizations.loading
                  : _getLanguageName(
                    userSession.currentLearningLanguage,
                    localizations,
                  );
          final voiceSubtitle =
              _isLoadingVoices
                  ? localizations.loading
                  : _voices.isEmpty
                  ? localizations.readAloudVoiceUnavailable
                  : (_selectedVoice?.name ??
                      localizations.readAloudVoiceAutomatic);
          final uiLang =
              localeProvider.isAutoDetectMode
                  ? '${localizations.autoDetection} (${_getUILanguageName(localeProvider.currentLanguageCode)})'
                  : _getUILanguageName(localeProvider.currentLanguageCode);

          return ListView(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(localizations.uiLanguage),
                subtitle: Text(uiLang),
                trailing: const Icon(Icons.edit),
                onTap: () => _showUILanguageSelectionDialog(context),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(localizations.nativeLanguage),
                subtitle: Text(nativeLang),
                trailing: const Icon(Icons.edit),
                onTap:
                    _isLoadingLanguages
                        ? null
                        : () => _showLanguageSelectionDialog(context),
              ),
              ListTile(
                leading: const Icon(Icons.school),
                title: Text(localizations.learningLanguage),
                subtitle: Text(learningLang),
                trailing: const Icon(Icons.edit),
                onTap:
                    _isLoadingLanguages
                        ? null
                        : () => _showLanguageSelectionDialog(context),
              ),
              ListTile(
                leading: const Icon(Icons.record_voice_over),
                title: Text(localizations.readAloudVoice),
                subtitle: Text(voiceSubtitle),
                trailing: const Icon(Icons.edit),
                // Disabled while loading, and on a device with no voice for
                // this language: the subtitle explains why rather than opening
                // an empty picker.
                onTap:
                    _isLoadingVoices || _voices.isEmpty
                        ? null
                        : () => _showVoiceSelectionDialog(context),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.workspace_premium),
                title: Text(localizations.subscriptionSettingsEntry),
                subtitle: Text(
                  (subscription?.hasPremiumFeatures ?? false)
                      ? localizations.subscriptionPremiumPlan
                      : localizations.subscriptionFreePlan,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap:
                    () => Navigator.of(
                      context,
                    ).pushNamed(Routes.subscriptionPaywall),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  Icons.exit_to_app,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  localizations.logoutButton,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.danger,
                  ),
                ),
                onTap: () => _logout(context),
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_forever,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  localizations.deleteAccount,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.danger,
                  ),
                ),
                subtitle: Text(localizations.deleteAccountSubtitle),
                onTap: () => _showDeleteAccountConfirmation(context),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(localizations.privacyPolicy),
                subtitle: Text(localizations.privacyPolicySubtitle),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => Navigator.of(context).pushNamed('/privacy-policy'),
              ),
              const SizedBox(height: 32),
              Center(
                child: Text(
                  'Version: ${AppConfig.version}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Add other settings items here as needed
            ],
          );
        },
      ),
    );
  }
}
