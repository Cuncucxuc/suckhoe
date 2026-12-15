import 'dart:typed_data';
import '../core/base/base_view_model.dart';
import '../data/repositories/chat_repository.dart';
import '../data/repositories/health_repository.dart';
import '../models/meal_analysis_model.dart';
import '../models/meal_model.dart';

class MealViewModel extends BaseViewModel {
  final HealthRepository _healthRepository;
  final ChatRepository _chatRepository;

  List<MealModel> _meals = [];
  bool _isAnalyzing = false;

  List<MealModel> get meals => List.unmodifiable(_meals);
  bool get isAnalyzing => _isAnalyzing;
  double get totalCaloriesToday =>
      _meals.fold(0.0, (sum, m) => sum + (m.calories ?? 0));

  MealViewModel({
    HealthRepository? healthRepository,
    ChatRepository? chatRepository,
  })  : _healthRepository = healthRepository ?? HealthRepository(),
        _chatRepository = chatRepository ?? ChatRepository();

  List<MealModel> getMealsByType(String type) =>
      _meals.where((m) => m.mealType == type).toList();

  Future<void> loadMeals(String userId, {DateTime? date}) async {
    await runBusyFuture(() async {
      _meals = await _healthRepository.getMeals(
        userId,
        date ?? DateTime.now(),
      );
    }, fallbackError: 'Không thể tải danh sách bữa ăn');
  }

  Future<void> addMeal(MealModel meal) async {
    await runBusyFuture(() async {
      final added = await _healthRepository.addMeal(meal);
      _meals.add(added);
    }, fallbackError: 'Không thể lưu bữa ăn');
  }

  Future<void> deleteMeal(String id) async {
    await runBusyFuture(() async {
      await _healthRepository.deleteMeal(id);
      _meals.removeWhere((m) => m.id == id);
    }, fallbackError: 'Không thể xóa bữa ăn');
  }

  Future<MealAnalysisResult?> analyzeMealImage(
    Uint8List imageBytes, {
    String mimeType = 'image/jpeg',
  }) async {
    _isAnalyzing = true;
    clearError();
    safeNotifyListeners();
    try {
      final result = await _chatRepository.analyzeMealImage(
        imageBytes,
        mimeType: mimeType,
      );
      return result;
    } catch (e) {
      setError('Lỗi phân tích ảnh món ăn: $e');
      return null;
    } finally {
      _isAnalyzing = false;
      safeNotifyListeners();
    }
  }
}
