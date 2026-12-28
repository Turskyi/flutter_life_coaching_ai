import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifecoach/ui/home/daily_question_selection.dart';
import 'package:lifecoach/ui/home/life_coach_question.dart';
import 'package:lifecoach/ui/home/question_selection_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LifeCoachQuestionCatalog catalog;
  int nextInstance = 0;

  DailyQuestionSelection selector() => DailyQuestionSelection(
    questions: catalog.questions,
    random: Random(19),
    createInstanceId: () => 'instance-${nextInstance++}',
  );

  setUp(() async {
    catalog = await LifeCoachQuestionCatalog.load();
    nextInstance = 0;
  });

  test('the catalog contains exactly the supplied 62 stable questions', () {
    expect(catalog.questions, hasLength(62));
    expect(catalog.questions.first.id, 'q01');
    expect(catalog.questions.last.id, 'q62');
    expect(
      catalog.questions.map((LifeCoachQuestion q) => q.id).toSet(),
      hasLength(62),
    );
    expect(
      catalog.questions
          .where((LifeCoachQuestion q) => q.context('en') != null)
          .map((LifeCoachQuestion q) => q.id),
      <String>[
        'q43',
        'q44',
        'q45',
        'q46',
        'q47',
        'q48',
        'q49',
        'q50',
        'q51',
        'q52',
        'q53',
        'q54',
        'q55',
        'q56',
        'q57',
        'q58',
        'q59',
        'q60',
        'q61',
        'q62',
      ],
    );
  });

  test(
    'daily selection draws across all 62 questions without category filters',
    () {
      final DailyQuestionSelection selection = selector();
      final DateTime now = DateTime(2026, 12, 27, 13);
      QuestionSelectionState state = selection.ensureForDate(
        state: null,
        localNow: now,
        language: 'en',
      );
      final Set<String> drawn = <String>{state.currentQuestionId};
      for (int i = 0; i < 61; i++) {
        state = selection.refresh(state: state, localNow: now, language: 'en');
        drawn.add(state.currentQuestionId);
      }
      expect(drawn, hasLength(62));
      expect(
        drawn,
        catalog.questions.map((LifeCoachQuestion q) => q.id).toSet(),
      );
    },
  );

  test(
    'refresh skips current and does not repeat until the bag is exhausted',
    () {
      final DailyQuestionSelection selection = selector();
      final DateTime now = DateTime(2026, 12, 27, 13);
      QuestionSelectionState state = selection.ensureForDate(
        state: null,
        localNow: now,
        language: 'uk',
      );
      final Set<String> drawn = <String>{state.currentQuestionId};
      for (int i = 0; i < 61; i++) {
        final String previousId = state.currentQuestionId;
        state = selection.refresh(state: state, localNow: now, language: 'uk');
        expect(state.currentQuestionId, isNot(previousId));
        expect(drawn.add(state.currentQuestionId), isTrue);
      }
      expect(drawn, hasLength(62));
      final String previousId = state.currentQuestionId;
      state = selection.refresh(state: state, localNow: now, language: 'uk');
      expect(state.currentQuestionId, isNot(previousId));
      expect(drawn, hasLength(62));
    },
  );

  test('a local date rollover selects a different question', () {
    final DailyQuestionSelection selection = selector();
    final QuestionSelectionState first = selection.ensureForDate(
      state: null,
      localNow: DateTime(2026, 12, 27, 23, 59),
      language: 'en',
    );
    final QuestionSelectionState nextDay = selection.ensureForDate(
      state: first,
      localNow: DateTime(2026, 12, 28),
      language: 'en',
    );
    expect(nextDay.selectedDate, '2026-12-28');
    expect(nextDay.currentQuestionId, isNot(first.currentQuestionId));
    expect(nextDay.instanceId, isNot(first.instanceId));
  });

  test('switching language preserves the selected question instance', () {
    final DailyQuestionSelection selection = selector();
    final QuestionSelectionState english = selection.ensureForDate(
      state: null,
      localNow: DateTime(2026, 12, 27),
      language: 'en',
    );
    final QuestionSelectionState ukrainian = selection.ensureForDate(
      state: english,
      localNow: DateTime(2026, 12, 27, 20),
      language: 'uk',
    );
    final LifeCoachQuestion question = catalog.byId(english.currentQuestionId)!;
    expect(ukrainian.currentQuestionId, english.currentQuestionId);
    expect(ukrainian.instanceId, english.instanceId);
    expect(ukrainian.language, 'uk');
    expect(question.text('en'), isNot(question.text('uk')));
  });

  test('context is appended to the assistant question on a new line', () {
    final LifeCoachQuestion question = catalog.byId('q43')!;
    expect(
      question.chatPrompt('en'),
      '${question.english}\n${question.englishContext}',
    );
    expect(
      question.chatPrompt('uk'),
      '${question.ukrainian}\n${question.ukrainianContext}',
    );
  });
}
