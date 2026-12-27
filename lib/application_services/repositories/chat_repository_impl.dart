import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifecoach/domain_services/chat_repository.dart';
import 'package:lifecoach/infrastructure/data_sources/remote/models/requests/chat_request/chat_request.dart';
import 'package:lifecoach/infrastructure/data_sources/remote/models/requests/chat_request/message_request.dart';
import 'package:lifecoach/infrastructure/data_sources/remote/rest/retrofit_client/retrofit_client.dart';
import 'package:models/models.dart';

@Injectable(as: ChatRepository)
class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._restClient);

  final RetrofitClient _restClient;

  @override
  Stream<String> sendChat(Chat chat) {
    final ChatRequest request = ChatRequest(
      userId: chat.user.id,
      messages: chat.messages.map((Message message) {
        return MessageRequest(
          role: message.owner.role,
          content: '${message.text}',
        );
      }).toList(),
    );

    if (kIsWeb) {
      return chat.usesEnglishLanguage
          ? _processResponse(_restClient.sendEnglishWebChatMessage(request))
          : _processResponse(_restClient.sendUkrainianWebChatMessage(request));
    } else if (Platform.isIOS) {
      if (chat.user.isAnonymous) {
        return chat.usesEnglishLanguage
            ? _processResponse(
                _restClient.sendAnonymousEnglishIosChatMessage(request),
              )
            : _processResponse(
                _restClient.sendAnonymousUkrainianIosChatMessage(request),
              );
      } else {
        return chat.usesEnglishLanguage
            ? _processResponse(_restClient.sendEnglishIosChatMessage(request))
            : _processResponse(
                _restClient.sendUkrainianIosChatMessage(request),
              );
      }
    } else if (Platform.isAndroid ||
        Platform.isMacOS ||
        Platform.isWindows ||
        Platform.isLinux ||
        (!Platform.isIOS && !kIsWeb)) {
      if (chat.user.isNotAnonymous) {
        return chat.usesEnglishLanguage
            ? _processResponse(
                _restClient.sendEnglishAndroidChatMessage(request),
              )
            : _processResponse(
                _restClient.sendUkrainianAndroidChatMessage(request),
              );
      } else {
        return chat.usesEnglishLanguage
            ? _processResponse(
                _restClient.sendEnglishAndroidAnonymousChatMessage(request),
              )
            : _processResponse(
                _restClient.sendUkrainianAndroidAnonymousChatMessage(request),
              );
      }
    } else {
      return _processResponse(
        _restClient.sendChatMessageOnUnknownPlatform(request),
      );
    }
  }

  Stream<String> _processResponse(Stream<String> response) {
    return response
        .transform(const LineSplitter())
        .map((String line) {
          if (line.startsWith('0:')) {
            // Content chunk: 0:"..."
            try {
              return jsonDecode(line.substring(2)) as String;
            } catch (_) {
              return '';
            }
          } else if (line.startsWith('2:')) {
            // Data chunk: 2:[{"model":"..."}]
            try {
              final List<dynamic> dataList = jsonDecode(line.substring(2));
              final dynamic modelData = dataList.firstWhere(
                (dynamic d) => d is Map && d.containsKey('model'),
                orElse: () => null,
              );
              if (modelData != null) {
                return '__MODEL__:${modelData['model']}';
              }
            } catch (_) {}
          }

          // Fallback for other formats or legacy
          final RegExp regex = RegExp(r'^\d+:"(.+)"$');
          final RegExpMatch? match = regex.firstMatch(line);
          final String content = match?.group(1) ?? '';

          // Simple unescape if it looks like it was escaped
          return content.replaceAll(r'\"', '"').replaceAll(r'\n', '\n');
        })
        .where((String s) => s.isNotEmpty);
  }
}
