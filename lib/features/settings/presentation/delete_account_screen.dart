import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/services/apple_auth_service.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Dedicated screen for account deletion accessible via deep link
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  static const routeName = '/account/delete';

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  bool _isDeleting = false;
  final TextEditingController _confirmationController = TextEditingController();
  bool _isConfirmationValid = false;
  late final GoogleAuthService _googleAuthService =
      locator.isRegistered<GoogleAuthService>()
      ? locator<GoogleAuthService>()
      : GoogleAuthService();
  late final AppleAuthService _appleAuthService =
      locator.isRegistered<AppleAuthService>()
      ? locator<AppleAuthService>()
      : AppleAuthService();
  String? _googleIdToken;
  bool _isGoogleSigningIn = false;
  AppleAuthCredential? _appleCredential;
  bool _isAppleSigningIn = false;
  static const String _requiredText = 'I AGREE';

  @override
  void initState() {
    super.initState();
    _confirmationController.addListener(_validateConfirmation);
  }

  @override
  void dispose() {
    _confirmationController.dispose();
    super.dispose();
  }

  void _validateConfirmation() {
    setState(() {
      _isConfirmationValid = _confirmationController.text == _requiredText;
    });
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
      } else {
        setState(() {
          _googleIdToken = idToken;
          _appleCredential = null;
        });
      }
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

  Future<void> _proceedWithDeletion(BuildContext context) async {
    final colors = context.newWordsPalette;
    final theme = Theme.of(context);
    final radii = context.newWordsRadii;
    final localizations = AppLocalizations.of(context)!;
    _googleIdToken = null;
    _appleCredential = null;
    if (!_isConfirmationValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.pleaseTypeConfirmation(_requiredText)),
          backgroundColor: colors.danger,
        ),
      );
      return;
    }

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
        title: Row(
          children: [
            Icon(Icons.warning_amber, color: colors.danger, size: 24),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                localizations.deleteAccount,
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizations.finalWarningTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.danger,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              Text(localizations.deleteAccountFinalWarning),
              const SizedBox(height: 16),
              Text(localizations.finalConfirmationQuestion),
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
                    onPressed: _isDeleting ? null : _signInWithApple,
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
                  child: Text(localizations.cancelButton),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.danger,
                    foregroundColor: colors.surface,
                    textStyle: theme.textTheme.labelLarge?.copyWith(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: radii.pill),
                  ),
                  child: Text(localizations.deletePermanentlyButton),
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

    setState(() {
      _isDeleting = true;
    });

    try {
      await accountService.deleteAccount(
        idToken: _appleCredential?.identityToken ?? _googleIdToken,
      );

      if (context.mounted) {
        setState(() {
          _isDeleting = false;
        });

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

        // Navigate to login screen
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      if (context.mounted) {
        setState(() {
          _isDeleting = false;
        });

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

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final colors = context.newWordsPalette;
    final theme = Theme.of(context);
    final radii = context.newWordsRadii;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.deleteAccount),
        backgroundColor: colors.surface,
        foregroundColor: colors.ink,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Make it responsive for web
          final isWideScreen = constraints.maxWidth > 600;
          final maxWidth = isWideScreen ? 600.0 : double.infinity;

          return Center(
            child: Container(
              width: maxWidth,
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight:
                        constraints.maxHeight - 32, // Account for padding
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Check if user is authenticated
                      if (!authProvider.isAuthenticated) ...[
                        Card(
                          color: colors.card,
                          elevation: 3,
                          shadowColor: colors.cardShadow,
                          shape: RoundedRectangleBorder(
                            borderRadius: radii.card,
                            side: BorderSide(color: colors.line),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.login,
                                  size: 48,
                                  color: colors.accent,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  localizations.loginRequired,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(color: colors.ink),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  localizations.loginRequiredMessage,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: colors.muted),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () => Navigator.of(
                                    context,
                                  ).pushReplacementNamed('/login'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colors.accent,
                                    foregroundColor: colors.surface,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: radii.pill,
                                    ),
                                  ),
                                  child: Text(localizations.loginButton),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ] else ...[
                        SizedBox(
                          width: double.infinity,
                          child: Card(
                            margin: EdgeInsets.zero,
                            color: colors.card,
                            elevation: 3,
                            shadowColor: colors.cardShadow,
                            shape: RoundedRectangleBorder(
                              borderRadius: radii.card,
                              side: BorderSide(color: colors.line),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // User is authenticated, show deletion UI
                                  Text(
                                    localizations.deleteAccountSubtitle,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: colors.ink,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    localizations.deleteAccountWarning,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: colors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    localizations.deleteAccountDataList,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '• ${localizations.deleteAccountData}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.muted,
                                    ),
                                  ),
                                  Text(
                                    '• ${localizations.deleteSettingsData}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.muted,
                                    ),
                                  ),
                                  Text(
                                    '• ${localizations.deleteVocabularyData}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.muted,
                                    ),
                                  ),
                                  Text(
                                    '• ${localizations.deleteStoriesData}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.muted,
                                    ),
                                  ),
                                  Text(
                                    '• ${localizations.deleteLearningProgressData}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    localizations.deleteAccountFinalWarning,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: colors.danger,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                  // Confirmation input section
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: colors.danger.withValues(
                                          alpha: 0.45,
                                        ),
                                        width: 1.5,
                                      ),
                                      borderRadius: radii.card,
                                      color: colors.danger.withValues(
                                        alpha: 0.06,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          localizations.typeToConfirm,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        const SizedBox(height: 12),
                                        TextField(
                                          controller: _confirmationController,
                                          decoration: InputDecoration(
                                            hintText:
                                                localizations.typeIAgreeHere,
                                            filled: true,
                                            fillColor: colors.surface,
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius: radii.input,
                                              borderSide: BorderSide(
                                                color: colors.line,
                                              ),
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius: radii.input,
                                              borderSide: BorderSide(
                                                color: colors.line,
                                              ),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderRadius: radii.input,
                                              borderSide: BorderSide(
                                                color: colors.danger,
                                                width: 2,
                                              ),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius: radii.input,
                                              borderSide: BorderSide(
                                                color: _isConfirmationValid
                                                    ? colors.accent
                                                    : colors.danger,
                                                width: 2,
                                              ),
                                            ),
                                            prefixIcon: Icon(
                                              _isConfirmationValid
                                                  ? Icons.check_circle
                                                  : Icons.error,
                                              color: _isConfirmationValid
                                                  ? colors.accent
                                                  : colors.danger,
                                            ),
                                            suffixText: _isConfirmationValid
                                                ? '✓'
                                                : '',
                                            suffixStyle: theme
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  color: colors.accent,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                ),
                                          ),
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: _isConfirmationValid
                                                    ? colors.accent
                                                    : colors.ink,
                                              ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _confirmationController.text.isEmpty
                                              ? localizations
                                                    .pleaseTypeExactText
                                              : _isConfirmationValid
                                              ? localizations
                                                    .confirmationTextMatches
                                              : localizations
                                                    .textMustMatchExactly,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                fontSize: 12,
                                                color:
                                                    _confirmationController
                                                        .text
                                                        .isEmpty
                                                    ? colors.muted
                                                    : _isConfirmationValid
                                                    ? colors.accent
                                                    : colors.danger,
                                                fontWeight: _isConfirmationValid
                                                    ? FontWeight.w500
                                                    : FontWeight.normal,
                                              ),
                                        ),
                                        const SizedBox(
                                          height: 16,
                                        ), // Space between input and button
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton(
                                            onPressed:
                                                (_isDeleting ||
                                                    !_isConfirmationValid)
                                                ? null
                                                : () => _proceedWithDeletion(
                                                    context,
                                                  ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: colors.danger,
                                              foregroundColor: colors.surface,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: radii.pill,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 16,
                                                  ),
                                              disabledBackgroundColor:
                                                  colors.line,
                                              disabledForegroundColor:
                                                  colors.muted,
                                            ),
                                            child: _isDeleting
                                                ? Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      SizedBox(
                                                        width: 16,
                                                        height: 16,
                                                        child:
                                                            CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                              color: colors
                                                                  .surface,
                                                            ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        localizations
                                                            .deletingAccount,
                                                      ),
                                                    ],
                                                  )
                                                : Text(
                                                    _isConfirmationValid
                                                        ? localizations
                                                              .deleteAccountPermanently
                                                        : localizations
                                                              .typeIAgreeToEnable,
                                                    style: theme
                                                        .textTheme
                                                        .labelLarge
                                                        ?.copyWith(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                  ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 24,
                                  ), // Space before cancel button
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton(
                                      onPressed: _isDeleting
                                          ? null
                                          : () => Navigator.of(context).pop(),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: colors.accent,
                                        side: BorderSide(
                                          color: colors.accent,
                                          width: 2,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: radii.pill,
                                        ),
                                      ),
                                      child: Text(localizations.cancelButton),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 32,
                                  ), // Extra bottom padding for web
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
