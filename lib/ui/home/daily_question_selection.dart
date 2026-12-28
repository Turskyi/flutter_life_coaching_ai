import 'dart:math';

import 'package:models/models.dart';

import 'life_coach_question.dart';
import 'question_selection_state.dart';

class DailyQuestionSelection {
  DailyQuestionSelection({
    required this.questions,
    Random? random,
    String Function()? createInstanceId,
  }) : _random = random ?? Random.secure(),
       _createInstanceId = createInstanceId ?? _newInstanceId;

  final List<LifeCoachQuestion> questions;
  final Random _random;
  final String Function() _createInstanceId;

  QuestionSelectionState ensureForDate({
    required QuestionSelectionState? state,
    required DateTime localNow,
    required String language,
  }) {
    final String today = dateKey(localNow);
    if (state != null &&
        state.selectedDate == today &&
        questions.any(
          (LifeCoachQuestion q) => q.id == state.currentQuestionId,
        )) {
      return state.withLanguage(language);
    }
    return _selectNext(prior: state, selectedDate: today, language: language);
  }

  QuestionSelectionState refresh({
    required QuestionSelectionState? state,
    required DateTime localNow,
    required String language,
  }) {
    return _selectNext(
      prior: state,
      selectedDate: dateKey(localNow),
      language: language,
    );
  }

  QuestionSelectionState _selectNext({
    required QuestionSelectionState? prior,
    required String selectedDate,
    required String language,
  }) {
    if (questions.isEmpty) {
      throw StateError('The coaching question catalog cannot be empty.');
    } else {
      final List<String> recent = <String>[
        ...?prior?.recentQuestionIds.where(
          (String id) => questions.any((LifeCoachQuestion q) => q.id == id),
        ),
      ];
      final String? currentId = prior?.currentQuestionId;
      if (currentId != null &&
          questions.any((LifeCoachQuestion q) => q.id == currentId)) {
        if (!recent.contains(currentId)) recent.add(currentId);
      }

      List<LifeCoachQuestion> available = questions
          .where((LifeCoachQuestion q) => !recent.contains(q.id))
          .toList(growable: false);
      if (available.isEmpty) {
        // Begin a new shuffle bag while keeping the current item in the bag so
        // refresh and date rollover never select the current question again.
        recent
          ..clear()
          ..addAll(currentId == null ? const <String>[] : <String>[currentId]);
        available = questions
            .where((LifeCoachQuestion q) => !recent.contains(q.id))
            .toList(growable: false);
      }

      final LifeCoachQuestion next =
          available[_random.nextInt(available.length)];
      recent.add(next.id);
      return QuestionSelectionState(
        currentQuestionId: next.id,
        selectedDate: selectedDate,
        instanceId: _createInstanceId(),
        recentQuestionIds: List<String>.unmodifiable(recent),
        language: Language.fromIsoLanguageCode(language).isoLanguageCode,
      );
    }
  }

  static String dateKey(DateTime localDate) =>
      '${localDate.year.toString().padLeft(4, '0')}-'
      '${localDate.month.toString().padLeft(2, '0')}-'
      '${localDate.day.toString().padLeft(2, '0')}';

  static String _newInstanceId() {
    final Random random = Random.secure();
    final String randomPart = List<String>.generate(4, (int _) {
      return random.nextInt(0x10000).toRadixString(16).padLeft(4, '0');
    }).join();
    return '${DateTime.now().microsecondsSinceEpoch}-$randomPart';
  }
}
