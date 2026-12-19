import 'word_explanation.dart';

/// The explanation returned by a tap-to-explain lookup.
///
/// Lookup deliberately does not create a user-word row. The server still
/// reports ownership so the client can render an already-saved word as added.
class LookupWordResponse {
  final WordExplanation explanation;
  final bool inMyList;

  const LookupWordResponse({required this.explanation, required this.inMyList});

  factory LookupWordResponse.fromJson(Map<String, dynamic> json) {
    return LookupWordResponse(
      explanation: WordExplanation.fromJson(
        json['explanation'] as Map<String, dynamic>,
      ),
      inMyList: json['inMyList'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'explanation': explanation.toJson(), 'inMyList': inMyList};
  }
}
