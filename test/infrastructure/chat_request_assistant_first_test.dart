import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifecoach/infrastructure/data_sources/remote/models/requests/chat_request/chat_request.dart';
import 'package:lifecoach/infrastructure/data_sources/remote/models/requests/chat_request/message_request.dart';

void main() {
  test('assistant-first widget conversation serializes in request order', () {
    const ChatRequest request = ChatRequest(
      messages: <MessageRequest>[
        MessageRequest(role: 'assistant', content: 'What is stopping you?'),
        MessageRequest(role: 'user', content: 'I am worried about failing.'),
      ],
    );

    final Map<String, dynamic> payload =
        jsonDecode(jsonEncode(request.toJson())) as Map<String, dynamic>;
    expect(payload, <String, Object>{
      'messages': <Map<String, String>>[
        <String, String>{
          'role': 'assistant',
          'content': 'What is stopping you?',
        },
        <String, String>{
          'role': 'user',
          'content': 'I am worried about failing.',
        },
      ],
      'userId': '',
    });
  });
}
