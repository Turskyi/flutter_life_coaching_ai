import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_question_chat_record.dart';

@lazySingleton
class WidgetQuestionChatStore {
  WidgetQuestionChatStore(this._preferences);

  static const String _storageKey = 'widget_question_chat_conversations';

  final SharedPreferences _preferences;
  _ActiveWidgetQuestionClaim? _activeClaim;

  /// Claims the widget instance for this open chat and returns its saved chat,
  /// if one already exists.
  WidgetQuestionChatRecord? claim({
    required String instanceId,
    required String questionId,
  }) {
    _activeClaim = _ActiveWidgetQuestionClaim(
      instanceId: instanceId,
      questionId: questionId,
    );
    return load(instanceId: instanceId, questionId: questionId);
  }

  /// Persists the user's answer while retaining the claim for streamed replies.
  Future<bool> consumeAnswer(List<Message> messages) {
    return saveClaimedConversation(messages);
  }

  /// Persists messages for the currently claimed widget conversation.
  Future<bool> saveClaimedConversation(List<Message> messages) async {
    final _ActiveWidgetQuestionClaim? claim = _activeClaim;
    if (claim == null) {
      return false;
    } else {
      return _save(
        instanceId: claim.instanceId,
        questionId: claim.questionId,
        messages: messages,
      );
    }
  }

  /// Releases the current chat's claim without deleting its saved conversation.
  void releaseClaim() {
    _activeClaim = null;
  }

  /// Deletes the claimed conversation and clears the current claim.
  Future<bool> removeClaimedConversation() async {
    final _ActiveWidgetQuestionClaim? claim = _activeClaim;
    _activeClaim = null;
    if (claim == null) {
      return false;
    } else {
      return _remove(claim.instanceId);
    }
  }

  WidgetQuestionChatRecord? load({
    required String instanceId,
    required String questionId,
  }) {
    final String? raw = _preferences.getString(_storageKey);
    if (raw == null) return null;
    try {
      final Map<String, dynamic> all = jsonDecode(raw) as Map<String, dynamic>;
      final dynamic recordValue = all[instanceId];
      if (recordValue is! Map<String, dynamic> ||
          recordValue['questionId'] != questionId) {
        return null;
      }
      final List<dynamic> values = recordValue['messages'] as List<dynamic>;
      final List<Message> messages = values
          .map((dynamic value) {
            final Map<String, dynamic> message = value as Map<String, dynamic>;
            final String role = message['role'] as String;
            final MessageOwner owner = MessageOwner.values.firstWhere(
              (MessageOwner item) => item.role == role,
            );
            return Message(
              owner: owner,
              text: StringBuffer(message['content'] as String),
            );
          })
          .toList(growable: false);
      return WidgetQuestionChatRecord(
        questionId: questionId,
        messages: messages,
      );
    } on FormatException catch (error, stackTrace) {
      debugPrint(
        'Ignoring malformed widget question chat history: $error\\n$stackTrace',
      );
      return null;
    } on TypeError catch (error, stackTrace) {
      debugPrint(
        'Ignoring invalid widget question chat history: $error\\n$stackTrace',
      );
      return null;
    } on StateError catch (error, stackTrace) {
      debugPrint(
        'Ignoring an unsupported role in widget question chat history: '
        '$error\\n$stackTrace',
      );
      return null;
    }
  }

  Future<bool> _save({
    required String instanceId,
    required String questionId,
    required List<Message> messages,
  }) async {
    final Map<String, dynamic> all = _readAll();
    all[instanceId] = <String, Object>{
      'questionId': questionId,
      'messages': messages
          .map(
            (Message message) => <String, String>{
              'role': message.owner.role,
              'content': message.text.toString(),
            },
          )
          .toList(growable: false),
    };
    return _preferences.setString(_storageKey, jsonEncode(all));
  }

  Future<bool> _remove(String instanceId) async {
    final Map<String, dynamic> all = _readAll();
    all.remove(instanceId);
    if (all.isEmpty) return _preferences.remove(_storageKey);
    return _preferences.setString(_storageKey, jsonEncode(all));
  }

  Map<String, dynamic> _readAll() {
    final String? raw = _preferences.getString(_storageKey);
    if (raw == null) return <String, dynamic>{};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } on FormatException catch (error, stackTrace) {
      debugPrint(
        'Resetting malformed widget question chat storage: $error\\n$stackTrace',
      );
      return <String, dynamic>{};
    } on TypeError catch (error, stackTrace) {
      debugPrint(
        'Resetting invalid widget question chat storage: $error\\n$stackTrace',
      );
      return <String, dynamic>{};
    }
  }
}

class _ActiveWidgetQuestionClaim {
  const _ActiveWidgetQuestionClaim({
    required this.instanceId,
    required this.questionId,
  });

  final String instanceId;
  final String questionId;
}
