import 'package:flutter/material.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/content_report_service.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/theme/new_words_theme.dart';

class ReportContentDialog extends StatefulWidget {
  const ReportContentDialog({super.key, required this.content, this.launcher});

  final ReportableContent content;
  final LegalLinkLauncher? launcher;

  static Future<bool?> show(
    BuildContext context, {
    required ReportableContent content,
    LegalLinkLauncher? launcher,
  }) {
    return showDialog<bool>(
      context: context,
      builder:
          (dialogContext) =>
              ReportContentDialog(content: content, launcher: launcher),
    );
  }

  @override
  State<ReportContentDialog> createState() => _ReportContentDialogState();
}

class _ReportContentDialogState extends State<ReportContentDialog> {
  final TextEditingController _noteController = TextEditingController();
  ContentReportReason _reason = ContentReportReason.offensive;
  bool _isSubmitting = false;
  bool _hasLaunchError = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _openEmail() async {
    setState(() {
      _isSubmitting = true;
      _hasLaunchError = false;
    });

    final launcher = widget.launcher ?? const UrlLauncherLegalLinkLauncher();
    bool opened = false;
    try {
      opened = await launcher.open(
        ContentReportService.buildMailtoUri(
          content: widget.content,
          reason: _reason,
          note: _noteController.text,
        ),
      );
    } catch (_) {
      opened = false;
    }

    if (!mounted) return;
    if (opened) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _isSubmitting = false;
      _hasLaunchError = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;

    return AlertDialog(
      title: Text(l10n.reportContentTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.reportContentDescription),
            const SizedBox(height: 12),
            DropdownButtonFormField<ContentReportReason>(
              key: const Key('report_reason'),
              initialValue: _reason,
              decoration: InputDecoration(
                labelText: l10n.reportReasonLabel,
                border: const OutlineInputBorder(),
              ),
              items:
                  ContentReportReason.values
                      .map(
                        (reason) => DropdownMenuItem<ContentReportReason>(
                          value: reason,
                          child: Text(_reasonLabel(l10n, reason)),
                        ),
                      )
                      .toList(),
              onChanged:
                  _isSubmitting
                      ? null
                      : (value) {
                        if (value == null) return;
                        setState(() => _reason = value);
                      },
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              enabled: !_isSubmitting,
              maxLength: 1000,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.reportNoteLabel,
                hintText: l10n.reportNoteHint,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            if (_hasLaunchError) ...[
              const SizedBox(height: 8),
              Text(
                l10n.reportEmailFailed,
                style: TextStyle(color: colors.danger),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed:
              _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _openEmail,
          child:
              _isSubmitting
                  ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : Text(l10n.reportOpenEmail),
        ),
      ],
    );
  }

  String _reasonLabel(
    AppLocalizations localizations,
    ContentReportReason reason,
  ) {
    return switch (reason) {
      ContentReportReason.offensive => localizations.reportReasonOffensive,
      ContentReportReason.wrong => localizations.reportReasonWrong,
      ContentReportReason.other => localizations.reportReasonOther,
    };
  }
}

class ReportContentButton extends StatelessWidget {
  const ReportContentButton({super.key, required this.content, this.launcher});

  final ReportableContent content;
  final LegalLinkLauncher? launcher;

  Future<void> _report(BuildContext context) async {
    final opened = await ReportContentDialog.show(
      context,
      content: content,
      launcher: launcher,
    );
    if (!context.mounted || opened != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.reportEmailOpened)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      icon: const Icon(Icons.flag_outlined),
      tooltip: l10n.reportContent,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      padding: EdgeInsets.zero,
      onPressed: () => _report(context),
    );
  }
}
