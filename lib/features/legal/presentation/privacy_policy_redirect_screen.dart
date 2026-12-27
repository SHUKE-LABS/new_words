import 'dart:async';

import 'package:flutter/material.dart';
import 'package:new_words/features/legal/presentation/open_legal_link.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/legal_link_launcher.dart';

/// Keeps the web app's `/privacy-policy` route working by sending it to the
/// policy page. The button is there in case the browser stays on this screen.
class PrivacyPolicyRedirectScreen extends StatefulWidget {
  const PrivacyPolicyRedirectScreen({
    super.key,
    this.legalLinkLauncher = const SameTabLegalLinkLauncher(),
  });

  final LegalLinkLauncher legalLinkLauncher;

  @override
  State<PrivacyPolicyRedirectScreen> createState() =>
      _PrivacyPolicyRedirectScreenState();
}

class _PrivacyPolicyRedirectScreenState
    extends State<PrivacyPolicyRedirectScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_open());
    });
  }

  Future<void> _open() =>
      openLegalLink(context, widget.legalLinkLauncher, newWordsPrivacyPolicy);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: TextButton(
          onPressed: _open,
          child: Text(AppLocalizations.of(context)!.privacyPolicy),
        ),
      ),
    );
  }
}
