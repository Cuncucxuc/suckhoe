import 'dart:typed_data';
import '../../models/chat_message_model.dart';
import '../../models/meal_analysis_model.dart';
import '../services/firestore_service.dart';
import '../services/gemini_service.dart';

class ChatRepository {
  final GeminiService _geminiService;
  final FirestoreService _firestoreService;

  ChatRepository({
    GeminiService? geminiService,
    FirestoreService? firestoreService,
  })  : _geminiService = geminiService ?? GeminiService(),
        _firestoreService = firestoreService ?? FirestoreService();

  Future<List<ChatMessageModel>> getChatHistory(
    String userId, {
    int limit = 50,
  }) =>
      _firestoreService.getChatMessages(userId, limit: limit);

  Future<ChatMessageModel> saveMessage(ChatMessageModel message) =>
      _firestoreService.addChatMessage(message);

  Future<void> clearChatHistory(String userId) =>
      _firestoreService.clearChatMessages(userId);

  Future<String> askAi(String message) => _geminiService.sendMessage(message);

  Future<MealAnalysisResult> analyzeMealImage(
    Uint8List imageBytes, {
    String mimeType = 'image/jpeg',
  }) =>
      _geminiService.analyzeMealImage(imageBytes, mimeType: mimeType);

  void resetSession() => _geminiService.resetChat();
}
