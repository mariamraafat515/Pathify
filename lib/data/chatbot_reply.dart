import 'models/chat_reference.dart';

/// Assistant turn: answer text plus Pathify sources used for the reply.
class ChatbotReply {
  const ChatbotReply({
    required this.text,
    this.references = const [],
  });

  final String text;
  final List<ChatReference> references;
}
