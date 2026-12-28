import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:models/models.dart';

class LifeCoachQuestion {
  const LifeCoachQuestion({
    required this.id,
    required this.category,
    required this.english,
    required this.ukrainian,
    this.englishContext,
    this.ukrainianContext,
  });

  factory LifeCoachQuestion.fromJson(Map<String, Object?> json) {
    final Map<String, Object?> context =
        (json['context'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    return LifeCoachQuestion(
      id: json['id'] as String,
      category: json['category'] as String,
      english: json['en'] as String,
      ukrainian: json['uk'] as String,
      englishContext: context['en'] as String?,
      ukrainianContext: context['uk'] as String?,
    );
  }

  final String id;
  final String category;
  final String english;
  final String ukrainian;
  final String? englishContext;
  final String? ukrainianContext;

  String text(String language) {
    return language == Language.uk.isoLanguageCode ? ukrainian : english;
  }

  String? context(String language) {
    return language == Language.uk.isoLanguageCode
        ? ukrainianContext
        : englishContext;
  }

  String chatPrompt(String language) {
    final String question = text(language);
    final String? contextLine = context(language);
    return contextLine == null || contextLine.isEmpty
        ? question
        : '$question\n$contextLine';
  }
}

class LifeCoachQuestionCatalog {
  const LifeCoachQuestionCatalog(this.questions);

  final List<LifeCoachQuestion> questions;

  LifeCoachQuestion? byId(String id) {
    for (final LifeCoachQuestion question in questions) {
      if (question.id == id) return question;
    }
    return null;
  }

  static Future<LifeCoachQuestionCatalog> load() async {
    final String json = await rootBundle.loadString(
      'assets/data/life_coach_questions.json',
    );
    final List<Object?> decoded = jsonDecode(json);
    return LifeCoachQuestionCatalog(
      decoded
          .map((Object? value) {
            if (value is Map<String, Object?>) {
              return LifeCoachQuestion.fromJson(value);
            } else {
              throw StateError('Invalid question data: $value');
            }
          })
          .toList(growable: false),
    );
  }
}
