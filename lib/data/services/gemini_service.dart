import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../models/meal_analysis_model.dart';

class GeminiService {
  static const String apiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'YOUR_GEMINI_API_KEY',
  );
  GenerativeModel? _model;
  ChatSession? _chat;

  void init({String? customApiKey}) {
    final key = (customApiKey != null && customApiKey.isNotEmpty) ? customApiKey : apiKey;
    if (key == 'YOUR_GEMINI_API_KEY' || key.isEmpty) {
      _model = null;
      _chat = null;
      return;
    }
    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: key,
      systemInstruction: Content.system('''
Bạn là trợ lý sức khỏe AI của ứng dụng SứcKhỏe+.
Nhiệm vụ:
- Giải đáp các câu hỏi về sức khỏe, dinh dưỡng, luyện tập thể thao
- Lên thực đơn, lịch tập cụ thể với định lượng và số liệu rõ ràng
- Giải thích ngắn gọn ý nghĩa các chỉ số sức khỏe (BMI, huyết áp, nhịp tim...)

Quy tắc BẮT BUỘC:
- ĐI THẲNG VÀO VẤN ĐỀ NGAY TỪ DÒNG ĐẦU TIÊN: không chào hỏi rườm rà ("Chào bạn", "Tuyệt vời!", "Việc xây dựng..."), không mở bài vòng vo.
- Trả lời ngắn gọn, súc tích, thực tế, dùng gạch đầu dòng kèm số liệu/định lượng cụ thể (gram, calo, phút...).
- Luôn trả lời bằng tiếng Việt.
- KHÔNG chẩn đoán bệnh hay kê đơn thuốc; chỉ nhắc đi khám bác sĩ ngắn gọn 1 câu nếu người dùng hỏi về triệu chứng bệnh lý bất thường.
'''),
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 4096,
      ),
    );
    _chat = _model?.startChat();
  }

  Future<String> sendMessage(String message) async {
    if (_chat == null) {
      init();
    }
    if (_chat == null) {
      return '🤖 Vui lòng cấu hình Gemini API Key trong services/gemini_service.dart để trò chuyện với AI.';
    }
    try {
      final response = await _chat!.sendMessage(Content.text(message));
      return response.text ?? 'Xin lỗi, tôi không thể phản hồi lúc này. Bạn thử lại nhé!';
    } catch (e) {
      return 'Lỗi kết nối với AI: $e';
    }
  }

  Future<MealAnalysisResult> analyzeMealImage(Uint8List imageBytes, {String mimeType = 'image/jpeg'}) async {
    if (_model == null) {
      init();
    }

    if (_model == null) {
      throw Exception('Vui lòng cấu hình Gemini API Key để phân tích ảnh món ăn.');
    }

    try {
      final prompt = TextPart('''
Bức ảnh này chứa một món ăn/bữa ăn. Hãy phân tích thành phần dinh dưỡng của bữa ăn trong ảnh.
Trả về KẾT QUẢ DUY NHẤT LÀ MỘT CHUỖI JSON (không kèm markdown ```json ```, không kèm chữ thừa):
{
  "foodName": "Tên món ăn (tiếng Việt)",
  "calories": 480,
  "protein": 22.5,
  "carbs": 55.0,
  "fat": 14.0,
  "details": "Mô tả khẩu phần và các thành phần chính",
  "advice": "Lời khuyên dinh dưỡng cho món ăn này"
}
''');
      final response = await _model!.generateContent([
        Content.multi([prompt, DataPart(mimeType, imageBytes)])
      ]);

      final text = response.text?.trim() ?? '';
      if (text.isEmpty) {
        throw Exception('AI không trả về kết quả phân tích.');
      }

      final cleanJson = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final Map<String, dynamic> parsed = jsonDecode(cleanJson);
      return MealAnalysisResult.fromMap(parsed);
    } catch (e) {
      debugPrint('Gemini vision error: $e');
      rethrow;
    }
  }

  void resetChat() {
    if (_model != null) {
      _chat = _model!.startChat();
    }
  }
}
