import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:new_words/features/settings/presentation/delete_account_confirmation.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/theme/new_words_theme.dart';

/// Dedicated screen for account deletion accessible via deep link.
class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  static const routeName = '/account/delete';

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.deleteAccount),
        backgroundColor: colors.surface,
        foregroundColor: colors.ink,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth > 600 ? 600.0 : double.infinity;

          return Center(
            child: Container(
              width: maxWidth,
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 32,
                  ),
                  child: authProvider.isAuthenticated
                      ? Card(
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
                            child: DeleteAccountConfirmation(
                              onCancel: () => Navigator.of(context).maybePop(),
                              onDeleted: () async {
                                await authProvider.logout();
                                if (!context.mounted) return;
                                Navigator.of(
                                  context,
                                ).pushReplacementNamed('/login');
                              },
                            ),
                          ),
                        )
                      : _LoginRequiredCard(
                          onLogin: () => Navigator.of(
                            context,
                          ).pushReplacementNamed('/login'),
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

class _LoginRequiredCard extends StatelessWidget {
  const _LoginRequiredCard({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final theme = Theme.of(context);

    return Card(
      color: colors.card,
      elevation: 3,
      shadowColor: colors.cardShadow,
      shape: RoundedRectangleBorder(
        borderRadius: radii.card,
        side: BorderSide(color: colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.login, size: 48, color: colors.accent),
            const SizedBox(height: 16),
            Text(
              localizations.loginRequired,
              style: theme.textTheme.headlineSmall?.copyWith(color: colors.ink),
            ),
            const SizedBox(height: 8),
            Text(
              localizations.loginRequiredMessage,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: colors.surface,
                shape: RoundedRectangleBorder(borderRadius: radii.pill),
              ),
              child: Text(localizations.loginButton),
            ),
          ],
        ),
      ),
    );
  }
}
