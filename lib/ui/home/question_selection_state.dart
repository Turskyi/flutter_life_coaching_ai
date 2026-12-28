import 'package:models/models.dart';

class QuestionSelectionState {
  const QuestionSelectionState({
    required this.currentQuestionId,
    required this.selectedDate,
    required this.instanceId,
    required this.recentQuestionIds,
    required this.language,
  });

  final String currentQuestionId;
  final String selectedDate;
  final String instanceId;
  final List<String> recentQuestionIds;
  final String language;

  QuestionSelectionState withLanguage(String code) {
    return QuestionSelectionState(
      currentQuestionId: currentQuestionId,
      selectedDate: selectedDate,
      instanceId: instanceId,
      recentQuestionIds: recentQuestionIds,
      language: Language.fromIsoLanguageCode(code).isoLanguageCode,
    );
  }
}
