import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifecoach/application_services/blocs/chat/bloc/chat_bloc.dart';
import 'package:lifecoach/domain_services/chat_repository.dart';
import 'package:lifecoach/domain_services/settings_repository.dart';
import 'package:lifecoach/infrastructure/data_sources/local/widget_question_chat_record.dart';
import 'package:lifecoach/infrastructure/data_sources/local/widget_question_chat_store.dart';
import 'package:mocktail/mocktail.dart';
import 'package:models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../test_mocks/mock_user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late WidgetQuestionChatStore store;
  late _FakeSettingsRepository settingsRepository;
  late MockUserRepository userRepository;
  late _RecordingChatRepository chatRepository;
  late ChatBloc bloc;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    preferences = await SharedPreferences.getInstance();
    store = WidgetQuestionChatStore(preferences);
    settingsRepository = _FakeSettingsRepository();
    userRepository = MockUserRepository();
    when(() => userRepository.getUser()).thenReturn(User.anonymous);
    chatRepository = _RecordingChatRepository();
    bloc = ChatBloc(chatRepository, settingsRepository, userRepository, store);
  });

  tearDown(() async {
    await bloc.close();
  });

  test(
    'duplicate widget taps reopen the claimed chat and consume the answer',
    () async {
      const OpenWidgetQuestionChatEvent openQuestion =
          OpenWidgetQuestionChatEvent(
            questionId: 'q07',
            instanceId: 'widget-1',
          );

      final Future<ChatInitial> firstOpen = _nextState<ChatInitial>(bloc);
      bloc.add(openQuestion);
      final ChatInitial opened = await firstOpen;

      expect(opened.messages, hasLength(1));
      expect(opened.messages.single.owner, MessageOwner.other);
      expect(
        opened.messages.single.text.toString(),
        'What do you truly want to do?',
      );
      expect(chatRepository.sentChats, isEmpty);

      final Future<ChatInitial> duplicateOpen = _nextState<ChatInitial>(bloc);
      bloc.add(openQuestion);
      final ChatInitial duplicate = await duplicateOpen;
      expect(duplicate.messages, hasLength(1));
      expect(duplicate.messages.single.owner, MessageOwner.other);

      final Completer<Chat> sentChat = Completer<Chat>();
      chatRepository.nextSend = sentChat;
      final Future<SentMessageState> sentState = _nextState<SentMessageState>(
        bloc,
      );
      bloc.add(
        const SendMessageEvent('I want to make more time for my family.'),
      );
      await sentState;

      final Chat request = await sentChat.future;
      expect(request.messages, hasLength(2));
      expect(request.messages[0].owner, MessageOwner.other);
      expect(
        request.messages[0].text.toString(),
        'What do you truly want to do?',
      );
      expect(request.messages[1].owner, MessageOwner.myself);
      expect(
        request.messages[1].text.toString(),
        'I want to make more time for my family.',
      );

      final WidgetQuestionChatRecord? consumed = store.load(
        instanceId: 'widget-1',
        questionId: 'q07',
      );
      expect(consumed, isNotNull);
      expect(consumed!.hasUserAnswer, isTrue);
      expect(consumed.messages, hasLength(2));

      final Future<ChatInitial> reopenAfterAnswer = _nextState<ChatInitial>(
        bloc,
      );
      bloc.add(openQuestion);
      final ChatInitial reopened = await reopenAfterAnswer;
      expect(reopened.messages, hasLength(2));
      expect(reopened.messages.first.owner, MessageOwner.other);
      expect(reopened.messages.last.owner, MessageOwner.myself);
      expect(chatRepository.sentChats, hasLength(1));
    },
  );

  test(
    'loading the initial chat releases the claim but keeps its saved record',
    () async {
      final Future<ChatInitial> openQuestion = _nextState<ChatInitial>(bloc);
      bloc.add(
        const OpenWidgetQuestionChatEvent(
          questionId: 'q07',
          instanceId: 'widget-2',
        ),
      );
      await openQuestion;

      final Completer<Chat> firstSend = Completer<Chat>();
      chatRepository.nextSend = firstSend;
      final Future<SentMessageState> firstSentState =
          _nextState<SentMessageState>(bloc);
      bloc.add(const SendMessageEvent('First widget answer.'));
      await firstSentState;
      await firstSend.future;

      final Future<ChatInitial> loadedInitialChat = _nextState<ChatInitial>(
        bloc,
      );
      bloc.add(const LoadingInitialChatStateEvent());
      await loadedInitialChat;

      final Completer<Chat> secondSend = Completer<Chat>();
      chatRepository.nextSend = secondSend;
      final Future<SentMessageState> secondSentState =
          _nextState<SentMessageState>(bloc);
      bloc.add(const SendMessageEvent('A regular follow-up message.'));
      await secondSentState;
      await secondSend.future;

      final WidgetQuestionChatRecord? saved = store.load(
        instanceId: 'widget-2',
        questionId: 'q07',
      );
      expect(saved, isNotNull);
      expect(saved!.hasUserAnswer, isTrue);
      expect(saved.messages, hasLength(2));
      expect(saved.messages.last.text.toString(), 'First widget answer.');
    },
  );

  test('clearing the open widget chat removes its claimed record', () async {
    final Future<ChatInitial> openQuestion = _nextState<ChatInitial>(bloc);
    bloc.add(
      const OpenWidgetQuestionChatEvent(
        questionId: 'q07',
        instanceId: 'widget-3',
      ),
    );
    await openQuestion;

    final Future<ChatInitial> clearedChat = _nextState<ChatInitial>(bloc);
    bloc.add(const ClearChatHistoryEvent());
    final ChatInitial cleared = await clearedChat;

    expect(cleared.messages, isEmpty);
    expect(store.load(instanceId: 'widget-3', questionId: 'q07'), isNull);
  });
}

Future<T> _nextState<T extends ChatState>(ChatBloc bloc) async {
  final ChatState next = await bloc.stream.firstWhere(
    (ChatState state) => state is T,
  );
  return next as T;
}

class _FakeSettingsRepository implements SettingsRepository {
  Language _language = Language.en;

  @override
  Language getLanguage() => _language;

  @override
  Future<bool> saveLanguageIsoCode(String languageIsoCode) async {
    _language = Language.fromIsoLanguageCode(languageIsoCode);
    return true;
  }

  @override
  bool isExpectationsShown() => false;

  @override
  Future<void> setExpectationsShown({required bool shown}) async {}
}

class _RecordingChatRepository implements ChatRepository {
  final List<Chat> sentChats = <Chat>[];
  Completer<Chat>? nextSend;

  @override
  Stream<String> sendChat(Chat chat) {
    sentChats.add(chat);
    final Completer<Chat>? completer = nextSend;
    if (completer != null && !completer.isCompleted) {
      completer.complete(chat);
    }
    return const Stream<String>.empty();
  }
}
