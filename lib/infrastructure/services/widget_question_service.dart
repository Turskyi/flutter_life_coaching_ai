import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:models/models.dart';

@lazySingleton
class WidgetQuestionService {
  const WidgetQuestionService();

  static const MethodChannel _channel = MethodChannel(
    'com.turskyi.lifecoach/question_widget',
  );

  Future<bool> syncLanguage(String languageCode) async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
      return true;
    } else {
      try {
        await _channel.invokeMethod<void>(
          'syncLanguage',
          languageCode == Language.uk.isoLanguageCode
              ? Language.uk.isoLanguageCode
              : Language.en.isoLanguageCode,
        );
        return true;
      } on PlatformException catch (error, stackTrace) {
        debugPrint(
          'Could not sync Life Coach Question widget language: $error\\n$stackTrace',
        );
        return false;
      } on MissingPluginException catch (error, stackTrace) {
        debugPrint(
          'Life Coach Question widget channel is unavailable: $error\\n$stackTrace',
        );
        return false;
      }
    }
  }
}
