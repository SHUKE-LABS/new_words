import 'package:flutter/material.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/entities/user.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';

/// The shared confirmation form used by Settings and the account-delete page.
///
/// Loading the profile here keeps both entry points on the same safe path: the
/// password field is present only when the server says that the account has a
/// password, and deletion cannot proceed until that decision is known.
class DeleteAccountConfirmation extends StatefulWidget {
  const DeleteAccountConfirmation({
    super.key,
    required this.onCancel,
    required this.onDeleted,
  });

  final VoidCallback onCancel;
  final Future<void> Function() onDeleted;

  @override
  State<DeleteAccountConfirmation> createState() =>
      _DeleteAccountConfirmationState();
}

class _DeleteAccountConfirmationState extends State<DeleteAccountConfirmation> {
  final TextEditingController _passwordController = TextEditingController();
  User? _profile;
  Object? _profileError;
  Object? _deletionError;
  bool _isLoadingProfile = true;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
    _loadProfile();
  }

  @override
  void dispose() {
    _passwordController
      ..removeListener(_onPasswordChanged)
      ..dispose();
    super.dispose();
  }

  bool get _hasPassword => _profile?.hasPassword ?? false;

  bool get _canDelete =>
      !_isLoadingProfile &&
      _profile != null &&
      !_isDeleting &&
      (!_hasPassword || _passwordController.text.isNotEmpty);

  void _onPasswordChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadProfile() async {
    if (mounted) {
      setState(() {
        _isLoadingProfile = true;
        _profile = null;
        _profileError = null;
        _deletionError = null;
        _passwordController.clear();
      });
    }

    try {
      final profile = await locator<AccountServiceV2>().getMyProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _isLoadingProfile = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _profileError = error;
        _isLoadingProfile = false;
      });
    }
  }

  Future<void> _deleteAccount() async {
    if (!_canDelete) return;

    final password = _hasPassword ? _passwordController.text : null;
    FocusScope.of(context).unfocus();
    // Do not keep a password in the field while the destructive request runs.
    _passwordController.clear();
    setState(() {
      _isDeleting = true;
      _deletionError = null;
    });

    try {
      await locator<AccountServiceV2>().deleteAccount(password: password);
      await widget.onDeleted();
    } catch (error) {
      if (!mounted) return;
      setState(() => _deletionError = error);
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  String _errorMessage(Object error) {
    if (error is ServiceException) return error.message;
    return error.toString();
  }

  Widget _dataLine(String text, ThemeData theme, NewWordsColors colors) {
    return Text(
      '• $text',
      style: theme.textTheme.bodyMedium?.copyWith(color: colors.muted),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final theme = Theme.of(context);

    return Column(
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
        _dataLine(localizations.deleteAccountData, theme, colors),
        _dataLine(localizations.deleteSettingsData, theme, colors),
        _dataLine(localizations.deleteVocabularyData, theme, colors),
        _dataLine(localizations.deleteStoriesData, theme, colors),
        _dataLine(localizations.deleteLearningProgressData, theme, colors),
        const SizedBox(height: 16),
        Text(
          localizations.deleteAccountFinalWarning,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.danger,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          localizations.deleteAccountSubscriptionWarning,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: 16),
        if (_isLoadingProfile)
          Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: colors.accent,
                  strokeWidth: 2,
                ),
              ),
              const SizedBox(width: 10),
              Text(localizations.loading),
            ],
          )
        else if (_profileError != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.danger.withValues(alpha: 0.06),
              borderRadius: radii.input,
              border: Border.all(color: colors.danger.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${localizations.deleteAccountProfileLoadFailed}: ${_errorMessage(_profileError!)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.danger,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _isDeleting ? null : _loadProfile,
                  child: Text(localizations.retryButton),
                ),
              ],
            ),
          )
        else if (_profile != null) ...[
          if (_profile!.email.trim().isNotEmpty) ...[
            Text(
              localizations.deleteAccountEmail(_profile!.email),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w700,
              ),
              softWrap: true,
            ),
            const SizedBox(height: 12),
          ],
          if (_hasPassword) ...[
            Text(
              localizations.deleteAccountPasswordPrompt,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passwordController,
              enabled: !_isDeleting,
              obscureText: true,
              autofocus: false,
              decoration: InputDecoration(
                labelText: localizations.passwordLabel,
                hintText: localizations.pleaseEnterPassword,
                prefixIcon: const Icon(Icons.lock_outline),
                border: OutlineInputBorder(borderRadius: radii.input),
              ),
            ),
          ],
        ],
        if (_deletionError != null) ...[
          const SizedBox(height: 12),
          Text(
            '${localizations.accountDeletionFailed}: ${_errorMessage(_deletionError!)}',
            style: theme.textTheme.bodyMedium?.copyWith(color: colors.danger),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: _isDeleting ? null : widget.onCancel,
                style: TextButton.styleFrom(
                  foregroundColor: colors.accent,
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
                onPressed: _canDelete ? _deleteAccount : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.danger,
                  foregroundColor: colors.surface,
                  disabledBackgroundColor: colors.line,
                  disabledForegroundColor: colors.muted,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: radii.pill),
                ),
                child: _isDeleting
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.surface,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(localizations.deletingAccount),
                          ],
                        ),
                      )
                    : Text(localizations.deleteAccountConfirm),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
