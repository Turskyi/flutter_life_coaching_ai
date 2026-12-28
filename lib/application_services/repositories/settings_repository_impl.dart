import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifecoach/domain_services/settings_repository.dart';
import 'package:lifecoach/infrastructure/services/widget_question_service.dart';
import 'package:models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

@Injectable(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._preferences, this._widgetQuestionService);

  final SharedPreferences _preferences;
  final WidgetQuestionService _widgetQuestionService;

  @override
  Language getLanguage() {
    final String? savedLanguageIsoCode = _preferences.getString(
      StorageKeys.languageIsoCode.key,
    );
    if (savedLanguageIsoCode != null) {
      return Language.fromIsoLanguageCode(savedLanguageIsoCode);
    } else {
      return Language.fromIsoLanguageCode(
        PlatformDispatcher.instance.locale.languageCode,
      );
    }
  }

  @override
  Future<bool> saveLanguageIsoCode(String languageIsoCode) async {
    final bool saved;
    try {
      saved = await _preferences.setString(
        StorageKeys.languageIsoCode.key,
        languageIsoCode,
      );
    } catch (error, stackTrace) {
      debugPrint('Could not save the selected language: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
    if (saved) {
      try {
        await _widgetQuestionService.syncLanguage(languageIsoCode);
      } catch (error, stackTrace) {
        debugPrint(
          'Language was saved, but widget language sync failed: $error',
        );
        debugPrintStack(stackTrace: stackTrace);
      }
      return true;
    } else {
      return false;
    }
  }

  @override
  bool isExpectationsShown() {
    return _preferences.getBool(StorageKeys.expectationsShown.key) ?? false;
  }

  @override
  Future<void> setExpectationsShown({required bool shown}) {
    return _preferences.setBool(StorageKeys.expectationsShown.key, shown);
  }
}
