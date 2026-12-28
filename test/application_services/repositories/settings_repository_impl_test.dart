import 'package:flutter_test/flutter_test.dart';
import 'package:lifecoach/application_services/repositories/settings_repository_impl.dart';
import 'package:lifecoach/infrastructure/services/widget_question_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockSharedPreferences extends Mock implements SharedPreferences {}

class _WidgetQuestionServiceFake extends WidgetQuestionService {
  int syncCount = 0;
  String? syncedLanguageCode;
  bool syncResult = true;
  Object? errorToThrow;

  @override
  Future<bool> syncLanguage(String languageCode) async {
    syncCount += 1;
    syncedLanguageCode = languageCode;

    final Object? error = errorToThrow;
    if (error != null) throw error;

    return syncResult;
  }
}

void main() {
  group('SettingsRepositoryImpl.saveLanguageIsoCode', () {
    late _MockSharedPreferences preferences;
    late _WidgetQuestionServiceFake widgetQuestionService;
    late SettingsRepositoryImpl repository;

    setUp(() {
      preferences = _MockSharedPreferences();
      widgetQuestionService = _WidgetQuestionServiceFake();
      repository = SettingsRepositoryImpl(preferences, widgetQuestionService);
    });

    test(
      'does not sync the widget when preferences return a save failure',
      () async {
        when(
          () => preferences.setString(any<String>(), any<String>()),
        ).thenAnswer((_) async => false);

        final bool saved = await repository.saveLanguageIsoCode('uk');

        expect(saved, isFalse);
        expect(widgetQuestionService.syncCount, 0);
      },
    );

    test(
      'does not sync the widget when preferences throw while saving',
      () async {
        when(
          () => preferences.setString(any<String>(), any<String>()),
        ).thenThrow(StateError('preferences unavailable'));

        final bool saved = await repository.saveLanguageIsoCode('uk');

        expect(saved, isFalse);
        expect(widgetQuestionService.syncCount, 0);
      },
    );

    test(
      'syncs the widget after preferences successfully save the language',
      () async {
        when(
          () => preferences.setString(any<String>(), any<String>()),
        ).thenAnswer((_) async => true);

        final bool saved = await repository.saveLanguageIsoCode('uk');

        expect(saved, isTrue);
        expect(widgetQuestionService.syncCount, 1);
        expect(widgetQuestionService.syncedLanguageCode, 'uk');
      },
    );

    test(
      'returns true when widget sync reports failure after the save',
      () async {
        when(
          () => preferences.setString(any<String>(), any<String>()),
        ).thenAnswer((_) async => true);
        widgetQuestionService.syncResult = false;

        final bool saved = await repository.saveLanguageIsoCode('en');

        expect(saved, isTrue);
        expect(widgetQuestionService.syncCount, 1);
        expect(widgetQuestionService.syncedLanguageCode, 'en');
      },
    );

    test('returns true when widget sync throws after the save', () async {
      when(
        () => preferences.setString(any<String>(), any<String>()),
      ).thenAnswer((_) async => true);
      widgetQuestionService.errorToThrow = StateError(
        'widget extension unavailable',
      );

      final bool saved = await repository.saveLanguageIsoCode('uk');

      expect(saved, isTrue);
      expect(widgetQuestionService.syncCount, 1);
    });
  });
}
