import 'package:uuid/uuid.dart';
import '../core/base/base_view_model.dart';
import '../data/repositories/chat_repository.dart';
import '../models/chat_message_model.dart';

class ChatViewModel extends BaseViewModel {
  final ChatRepository _repository;
  final Uuid _uuid = const Uuid();

  List<ChatMessageModel> _messages = [];
  bool _isTyping = false;
  String? _userId;

  List<ChatMessageModel> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;

  ChatViewModel({ChatRepository? repository})
      : _repository = repository ?? ChatRepository();

  Future<void> initialize(String userId) async {
    if (_userId != null && _userId != userId) {
      _repository.resetSession();
    }
    _userId = userId;
    await runBusyFuture(() async {
      _messages = await _repository.getChatHistory(userId);
    }, fallbackError: 'Không thể tải lịch sử trò chuyện');
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _userId == null) return;

    final userMsg = ChatMessageModel(
      id: _uuid.v4(),
      userId: _userId!,
      content: trimmed,
      isUser: true,
      createdAt: DateTime.now(),
    );
    _messages.add(userMsg);
    _isTyping = true;
    safeNotifyListeners();

    try {
      await _repository.saveMessage(userMsg);
    } catch (_) {}

    String responseText;
    try {
      responseText = await _repository.askAi(trimmed);
    } catch (e) {
      responseText = 'Lỗi kết nối với AI: $e';
    } finally {
      _isTyping = false;
    }

    final aiMsg = ChatMessageModel(
      id: _uuid.v4(),
      userId: _userId!,
      content: responseText,
      isUser: false,
      createdAt: DateTime.now(),
    );
    _messages.add(aiMsg);
    safeNotifyListeners();

    try {
      await _repository.saveMessage(aiMsg);
    } catch (_) {}
  }

  Future<void> clearChat() async {
    _messages.clear();
    _repository.resetSession();
    safeNotifyListeners();
    if (_userId != null) {
      try {
        await _repository.clearChatHistory(_userId!);
      } catch (_) {}
    }
  }
}
