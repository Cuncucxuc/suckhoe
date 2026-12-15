import '../core/base/base_view_model.dart';
import '../data/repositories/health_repository.dart';
import '../models/exercise_model.dart';

class ExerciseViewModel extends BaseViewModel {
  final HealthRepository _repository;

  List<ExerciseModel> _exercises = [];

  List<ExerciseModel> get exercises => List.unmodifiable(_exercises);
  int get totalMinutesToday =>
      _exercises.fold(0, (sum, e) => sum + e.durationMinutes);
  int get totalCaloriesToday =>
      _exercises.fold(0, (sum, e) => sum + (e.caloriesBurned ?? 0));

  ExerciseViewModel({HealthRepository? repository})
      : _repository = repository ?? HealthRepository();

  Future<void> loadExercises(String userId, {DateTime? date}) async {
    await runBusyFuture(() async {
      _exercises = await _repository.getExercises(
        userId,
        date: date ?? DateTime.now(),
      );
    }, fallbackError: 'Không thể tải danh sách bài tập');
  }

  Future<void> addExercise(ExerciseModel exercise) async {
    await runBusyFuture(() async {
      final added = await _repository.addExercise(exercise);
      _exercises.insert(0, added);
    }, fallbackError: 'Không thể lưu bài tập');
  }

  Future<void> deleteExercise(String id) async {
    await runBusyFuture(() async {
      await _repository.deleteExercise(id);
      _exercises.removeWhere((e) => e.id == id);
    }, fallbackError: 'Không thể xóa bài tập');
  }
}
