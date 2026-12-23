import 'package:flutter/material.dart';
import 'package:new_words/common/constants/language_constants.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/theme/new_words_theme.dart';

class LanguageSelectionDialog extends StatefulWidget {
  final String? currentNativeLanguage;
  final String? currentLearningLanguage;
  final Function(String nativeLanguage, String learningLanguage)
  onLanguagesSelected;

  /// Overrides the default "Change Languages" title.
  final String? title;

  /// Set when the choice is mandatory and the widget is a screen's body rather
  /// than a dialog route: signing out replaces cancelling, and the widget never
  /// pops, because its parent swaps it out once the languages are saved.
  final VoidCallback? onSignOut;

  const LanguageSelectionDialog({
    super.key,
    required this.currentNativeLanguage,
    required this.currentLearningLanguage,
    required this.onLanguagesSelected,
    this.title,
    this.onSignOut,
  });

  @override
  State<LanguageSelectionDialog> createState() =>
      _LanguageSelectionDialogState();
}

class _LanguageSelectionDialogState extends State<LanguageSelectionDialog> {
  late String _selectedNativeLanguage;
  late String _selectedLearningLanguage;
  bool _isLoading = false;
  bool _isLoadingLanguages = true;
  List<Language> _availableLanguages = [];
  final SettingsServiceV2 _settingsService = locator<SettingsServiceV2>();

  @override
  void initState() {
    super.initState();
    _selectedNativeLanguage = widget.currentNativeLanguage ?? 'en';
    _selectedLearningLanguage = widget.currentLearningLanguage ?? 'en';
    _loadLanguages();
  }

  Future<void> _loadLanguages() async {
    try {
      final languages = await _settingsService.getSupportedLanguages();
      if (!mounted) return;
      if (languages.isNotEmpty) {
        setState(() {
          _availableLanguages = languages;
          _validateSelectedLanguages();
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

  void _validateSelectedLanguages() {
    final availableCodes =
        _availableLanguages.map((lang) => lang.code).toList();

    // If current native language is not in the available list, default to 'en'
    if (!availableCodes.contains(_selectedNativeLanguage)) {
      _selectedNativeLanguage =
          availableCodes.contains('en') ? 'en' : availableCodes.first;
    }

    // If current learning language is not in the available list, default to 'en' or first available
    if (!availableCodes.contains(_selectedLearningLanguage)) {
      _selectedLearningLanguage =
          availableCodes.contains('en') ? 'en' : availableCodes.first;
    }

    // Ensure they are different
    if (_selectedNativeLanguage == _selectedLearningLanguage &&
        availableCodes.length > 1) {
      _selectedLearningLanguage = availableCodes.firstWhere(
        (code) => code != _selectedNativeLanguage,
        orElse: () => availableCodes.first,
      );
    }
  }

  void _useFallbackLanguages() {
    if (!mounted) return;
    setState(() {
      _availableLanguages = LanguageConstants.supportedLanguages;
      _validateSelectedLanguages();
      _isLoadingLanguages = false;
    });
    final localizations = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizations.usingOfflineLanguageList),
        duration: Duration(seconds: 2),
      ),
    );
  }

  bool _isValidSelection() {
    return _selectedNativeLanguage != _selectedLearningLanguage;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.newWordsPalette;
    final theme = Theme.of(context);
    final radii = context.newWordsRadii;
    final localizations = AppLocalizations.of(context)!;

    InputDecoration dropdownDecoration(String label) {
      return InputDecoration(
        labelText: label,
        filled: true,
        fillColor: colors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: radii.input,
          borderSide: BorderSide(color: colors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radii.input,
          borderSide: BorderSide(color: colors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radii.input,
          borderSide: BorderSide(color: colors.accent, width: 2),
        ),
      );
    }

    return AlertDialog(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 18,
      shape: RoundedRectangleBorder(borderRadius: radii.dialog),
      titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      title: Row(
        children: [
          Icon(Icons.language, color: colors.accent, size: 24),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              widget.title ?? localizations.changeLanguagesTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.ink,
                fontFamily: 'Baloo 2',
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child:
            _isLoadingLanguages
                ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: colors.accent),
                    const SizedBox(height: 16),
                    Text(localizations.loadingLanguagesText),
                  ],
                )
                : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedNativeLanguage,
                      decoration: dropdownDecoration(
                        localizations.nativeLanguageLabel,
                      ),
                      items:
                          _availableLanguages.map((language) {
                            return DropdownMenuItem<String>(
                              value: language.code,
                              child: Text(language.name),
                            );
                          }).toList(),
                      onChanged:
                          _isLoading || _isLoadingLanguages
                              ? null
                              : (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _selectedNativeLanguage = newValue;
                                  });
                                }
                              },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedLearningLanguage,
                      decoration: dropdownDecoration(
                        localizations.learningLanguageLabel,
                      ),
                      items:
                          _availableLanguages.map((language) {
                            return DropdownMenuItem<String>(
                              value: language.code,
                              child: Text(language.name),
                            );
                          }).toList(),
                      onChanged:
                          _isLoading || _isLoadingLanguages
                              ? null
                              : (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _selectedLearningLanguage = newValue;
                                  });
                                }
                              },
                    ),
                    if (!_isValidSelection())
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          localizations.languagesMustDiffer,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.danger,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      actions: [
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed:
                    _isLoading || _isLoadingLanguages
                        ? null
                        : widget.onSignOut ??
                            () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: colors.accent,
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: radii.pill,
                    side: BorderSide(color: colors.accent, width: 2),
                  ),
                ),
                child: Text(
                  widget.onSignOut == null
                      ? localizations.cancelButton
                      : localizations.logoutButton,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed:
                    _isLoading || _isLoadingLanguages || !_isValidSelection()
                        ? null
                        : () async {
                          setState(() {
                            _isLoading = true;
                          });

                          try {
                            await widget.onLanguagesSelected(
                              _selectedNativeLanguage,
                              _selectedLearningLanguage,
                            );
                            if (context.mounted && widget.onSignOut == null) {
                              Navigator.of(context).pop();
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${localizations.failedToUpdateLanguages} '
                                    '${e.toString()}',
                                  ),
                                  backgroundColor: colors.danger,
                                ),
                              );
                            }
                          } finally {
                            if (mounted) {
                              setState(() {
                                _isLoading = false;
                              });
                            }
                          }
                        },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: colors.surface,
                  disabledBackgroundColor: colors.accent.withValues(alpha: .45),
                  disabledForegroundColor: colors.surface,
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: radii.pill),
                ),
                child:
                    _isLoading
                        ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.surface,
                          ),
                        )
                        : Text(localizations.saveButton),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
