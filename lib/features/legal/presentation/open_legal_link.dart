import 'package:flutter/material.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/legal_link_launcher.dart';

/// Opens [uri], and says so in a snackbar when it cannot be opened.
Future<void> openLegalLink(
  BuildContext context,
  LegalLinkLauncher launcher,
  Uri uri,
) async {
  final opened = await launcher.open(uri);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.subscriptionLinkFailed),
      ),
    );
  }
}
