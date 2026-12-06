import 'package:flutter/material.dart';

import '../../app_config.dart';
import '../../generated/app_localizations.dart';
import '../../theme/new_words_theme.dart';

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
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _textController,
              autofocus: !AppConfig.isIOSWeb,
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
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(widget.localizations.cancelButton),
        ),
        TextButton(
          onPressed: _isSubmitting ? null : _submit,
          child:
              _isSubmitting
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : Text(
                    widget.confirmButtonText ??
                        widget.localizations.confirmButton,
                  ),
        ),
      ],
    );
  }
}
