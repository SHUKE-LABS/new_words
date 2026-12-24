import 'package:flutter/material.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/utils/util.dart';
import 'package:provider/provider.dart';

/// Shows the words of one review queue in turn, each on the word card, and
/// closes after the last grade.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.queue, this.reportLauncher});

  final List<WordExplanation> queue;
  final LegalLinkLauncher? reportLauncher;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _index = 0;

  Future<bool> _grade(ReviewGrade grade) async {
    final memories = Provider.of<MemoriesProvider>(context, listen: false);
    final vocabulary = Provider.of<VocabularyProvider>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final localizations = AppLocalizations.of(context)!;

    try {
      final state = await memories.gradeReview(widget.queue[_index], grade);
      vocabulary.applyReviewState(state);
    } catch (e) {
      if (mounted) {
        Util.showError(messenger, e is ServiceException ? e.message : '$e');
      }
      return false;
    }

    if (!mounted) {
      // The learner left before the grade was saved, so the reload on leaving
      // may have counted this word as still due.
      memories.loadDueReview();
      return true;
    }
    if (_index < widget.queue.length - 1) {
      setState(() => _index++);
    } else {
      Navigator.of(context).pop();
      Util.showInfo(messenger, localizations.reviewComplete);
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WordDetailScreen(
      key: ValueKey(_index), // A new word starts hidden and ungraded.
      wordExplanation: widget.queue[_index],
      reportLauncher: widget.reportLauncher,
      review: WordReview(
        position: _index + 1,
        total: widget.queue.length,
        onGrade: _grade,
      ),
    );
  }
}
