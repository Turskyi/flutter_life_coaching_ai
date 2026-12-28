import 'package:models/models.dart';

class WidgetQuestionChatRecord {
  const WidgetQuestionChatRecord({
    required this.questionId,
    required this.messages,
  });

  final String questionId;
  final List<Message> messages;

  bool get hasUserAnswer {
    return messages.any((Message message) {
      return message.owner == MessageOwner.myself;
    });
  }
}
