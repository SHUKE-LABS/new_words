import 'package:flutter/material.dart';

import '../../app_config.dart';
import '../../generated/app_localizations.dart';
import '../../theme/new_words_theme.dart';
import 'hedgehog.dart';

class CommonInputDialog extends StatefulWidget {
  final String title;
  final List<String? Function(String?)> validators;
  final Future<dynamic> Function(String) onConfirm;
  final AppLocalizations localizations;
  final String? confirmButtonText;
  final String? Function()? nullResultMessage;

  const CommonInputDialog({
    super.key,
    required this.title,
    required this.validators,
    required this.onConfirm,
    required this.localizations,
    this.confirmButtonText,
    this.nullResultMessage,
  });

  static Future<dynamic> show(
    BuildContext context, {
    required String title,
    required List<String? Function(String?)> validators,
    required Future<dynamic> Function(String) onConfirm,
    AppLocalizations? localizations,
    String? confirmButtonText,
    String? Function()? nullResultMessage,
  }) async {
    final l10n = localizations ?? AppLocalizations.of(context)!;
    return showDialog<dynamic>(
      context: context,
      barrierDismissible: false,
      barrierColor: Theme.of(
        context,
      ).newWordsPalette.ink.withValues(alpha: 0.28),
      builder:
          (context) => CommonInputDialog(
            title: title,
            validators: validators,
            onConfirm: onConfirm,
            localizations: l10n,
            confirmButtonText: confirmButtonText,
            nullResultMessage: nullResultMessage,
          ),
    );
  }

  @override
  State<CommonInputDialog> createState() => _CommonInputDialogState();
}

class _CommonInputDialogState extends State<CommonInputDialog> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_isSubmitting) return;

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
        _errorMessage = null;
      });
      try {
        final result = await widget.onConfirm(_textController.text);
        if (mounted) {
          if (result != null) {
            Navigator.of(context).pop(result);
          } else {
            setState(() {
              _isSubmitting = false;
              _errorMessage =
                  widget.nullResultMessage?.call() ??
                  widget.localizations.couldNotAddWord;
            });
          }
        }
      } catch (error) {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
            _errorMessage = error.toString();
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final actionTextStyle = theme.textTheme.labelLarge!.copyWith(
      fontFamily: 'Nunito',
      fontWeight: FontWeight.w800,
    );

    return AlertDialog(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 18,
      shape: RoundedRectangleBorder(borderRadius: radii.dialog),
      titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      title: Row(
        children: [
          const Hedgehog(pose: HedgehogPose.idle, size: 36),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              widget.title,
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
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _textController,
              autofocus: !AppConfig.isIOSWeb,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.ink,
                fontFamily: 'Nunito',
              ),
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                filled: true,
                fillColor: colors.background,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: radii.input,
                  borderSide: BorderSide(color: colors.accent, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: radii.input,
                  borderSide: BorderSide(color: colors.accent, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: radii.input,
                  borderSide: BorderSide(color: colors.accent, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: radii.input,
                  borderSide: BorderSide(color: colors.danger),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: radii.input,
                  borderSide: BorderSide(color: colors.danger, width: 2),
                ),
              ),
              validator: (value) {
                for (final validator in widget.validators) {
                  final error = validator(value);
                  if (error != null) return error;
                }
                return null;
              },
              onFieldSubmitted: (value) => _submit(),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.newWordsPalette.danger,
                ),
              ),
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
                onPressed:
                    _isSubmitting ? null : () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: colors.accent,
                  textStyle: actionTextStyle,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: radii.pill,
                    side: BorderSide(color: colors.accent, width: 2),
                  ),
                ),
                child: Text(widget.localizations.cancelButton),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextButton(
                onPressed: _isSubmitting ? null : _submit,
                style: TextButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: colors.surface,
                  disabledBackgroundColor: colors.accent.withValues(
                    alpha: 0.45,
                  ),
                  disabledForegroundColor: colors.surface,
                  textStyle: actionTextStyle,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: radii.pill),
                ),
                child:
                    _isSubmitting
                        ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.surface,
                            ),
                          ),
                        )
                        : Text(
                          widget.confirmButtonText ??
                              widget.localizations.confirmButton,
                        ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
