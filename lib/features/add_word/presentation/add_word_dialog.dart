import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/common_input_dialog.dart';
import '../../../common/constants/api_constants.dart';
import '../../../common/constants/app_constants.dart';
import '../../../common/constants/routes.dart';
import '../../../entities/word_explanation.dart';
import '../../../generated/app_localizations.dart';
import '../../../providers/vocabulary_provider.dart';
import '../../../utils/error_text.dart';
import '../../../utils/input_validators.dart';
import '../../word_detail/presentation/word_detail_screen.dart';

class AddWordDialog {
  static Future<void> show(
    BuildContext context, {
    bool replacePage = false,
  }) async {
    final localizations = AppLocalizations.of(context)!;
    String? nullResultMessage;
    final result = await CommonInputDialog.show(
      context,
      title: localizations.gotNewWordTitle,
      localizations: localizations,
      confirmButtonText: localizations.addWordConfirmButton,
      validators: [
        InputValidators.required(localizations.enterWordOrPhrase),
        InputValidators.maxLength(
          AppConstants.maxWordLength,
          localizations.tooLongMaxCharacters,
        ),
        InputValidators.containsLetter(localizations.needsAtLeastOneLetter),
      ],
      nullResultMessage:
          () => nullResultMessage ?? localizations.couldNotAddWord,
      onConfirm: (word) async {
        nullResultMessage = null;
        try {
          final provider = Provider.of<VocabularyProvider>(
            context,
            listen: false,
          );
          final added = await provider.addNewWord(word);
          // addNewWord captures service failures in addError instead of
          // rethrowing, so a null result is the only signal the dialog gets.
          if (provider.addErrorCode ==
                  ApiConstants.freeWordCapReachedErrorCode &&
              context.mounted) {
            await Navigator.of(context).pushNamed(Routes.subscriptionPaywall);
            // The paywall handled this submission. Return a non-null result
            // so the input dialog closes without opening word detail.
            return true;
          }
          if (added == null && context.mounted) {
            final error = provider.addError;
            nullResultMessage =
                error == null
                    ? localizations.couldNotAddWord
                    : "${localizations.couldNotAddWord} "
                        "${errorText(localizations, error)}";
          }
          return added;
        } catch (e) {
          if (context.mounted) {
            nullResultMessage =
                "${localizations.couldNotAddWord} ${errorText(localizations, e)}";
          }
        }
      },
    );

    if (result is WordExplanation && context.mounted) {
      if (replacePage) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => WordDetailScreen(wordExplanation: result),
          ),
        );
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => WordDetailScreen(wordExplanation: result),
          ),
        );
      }
    }
  }
}
