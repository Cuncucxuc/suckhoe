import '../core/base/base_view_model.dart';
import '../data/repositories/health_repository.dart';
import '../models/exercise_model.dart';
import '../models/meal_model.dart';
import '../models/water_intake_model.dart';

class DailyConsumption {
  final DateTime date;
  final double caloriesIn;
  final int waterMl;
  final int caloriesOut;
  final int exerciseMinutes;

  const DailyConsumption({
    required this.date,
    this.caloriesIn = 0,
    this.waterMl = 0,
    this.caloriesOut = 0,
    this.exerciseMinutes = 0,
  });
}

class WeeklyStatsViewModel extends BaseViewModel {
  final HealthRepository _repository;

  DateTime _weekStart = _mondayOf(DateTime.now());
  List<DailyConsumption> _days = [];
  int _selectedDayIndex = DateTime.now().weekday - 1;

  WeeklyStatsViewModel({HealthRepository? repository})
      : _repository = repository ?? HealthRepository() {
    _days = _buildEmptyWeek(_weekStart);
  }

  DateTime get weekStart => _weekStart;
  DateTime get weekEnd => _weekStart.add(const Duration(days: 6));
  List<DailyConsumption> get days => List.unmodifiable(_days);
  int get selectedDayIndex => _selectedDayIndex.clamp(0, 6);
  DailyConsumption get selectedDay => _days[selectedDayIndex];

  bool get isCurrentWeek {
    final currentMonday = _mondayOf(DateTime.now());
    return _weekStart.year == currentMonday.year &&
        _weekStart.month == currentMonday.month &&
        _weekStart.day == currentMonday.day;
  }

  bool get canGoNextWeek => !isCurrentWeek;

  double get totalCaloriesIn => _days.fold(0.0, (s, d) => s + d.caloriesIn);
  int get totalWaterMl => _days.fold(0, (s, d) => s + d.waterMl);
  int get totalCaloriesOut => _days.fold(0, (s, d) => s + d.caloriesOut);
  int get totalExerciseMinutes => _days.fold(0, (s, d) => s + d.exerciseMinutes);

  double get avgCaloriesIn => totalCaloriesIn / 7;
  int get avgWaterMl => (totalWaterMl / 7).round();
  int get avgCaloriesOut => (totalCaloriesOut / 7).round();

  static DateTime _mondayOf(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }

  static List<DailyConsumption> _buildEmptyWeek(DateTime monday) {
    return List.generate(
      7,
      (i) => DailyConsumption(date: monday.add(Duration(days: i))),
    );
  }

  void selectDay(int index) {
    if (index < 0 || index > 6 || index == _selectedDayIndex) return;
    _selectedDayIndex = index;
    safeNotifyListeners();
  }

  Future<void> loadWeek(String userId, {DateTime? weekStart}) async {
    if (weekStart != null) {
      _weekStart = _mondayOf(weekStart);
      _selectedDayIndex = isCurrentWeek ? DateTime.now().weekday - 1 : 0;
    }

    final start = _weekStart;
    final endExclusive = start.add(const Duration(days: 7));

    await runBusyFuture(() async {
      final results = await Future.wait([
        _repository.getMealsInRange(userId, start, endExclusive),
        _repository.getWaterIntakeInRange(userId, start, endExclusive),
        _repository.getExercisesInRange(userId, start, endExclusive),
      ]);

      final meals = results[0] as List<MealModel>;
      final waters = results[1] as List<WaterIntakeModel>;
      final exercises = results[2] as List<ExerciseModel>;

      final calInByDay = List<double>.filled(7, 0);
      final waterByDay = List<int>.filled(7, 0);
      final calOutByDay = List<int>.filled(7, 0);
      final minsByDay = List<int>.filled(7, 0);

      for (final m in meals) {
        final idx = DateTime(m.eatenAt.year, m.eatenAt.month, m.eatenAt.day)
            .difference(start)
            .inDays;
        if (idx >= 0 && idx < 7) {
          calInByDay[idx] += m.calories ?? 0;
        }
      }

      for (final w in waters) {
        final idx = DateTime(w.loggedAt.year, w.loggedAt.month, w.loggedAt.day)
            .difference(start)
            .inDays;
        if (idx >= 0 && idx < 7) {
          waterByDay[idx] += w.amountMl;
        }
      }

      for (final e in exercises) {
        final idx = DateTime(e.exercisedAt.year, e.exercisedAt.month, e.exercisedAt.day)
            .difference(start)
            .inDays;
        if (idx >= 0 && idx < 7) {
          calOutByDay[idx] += e.caloriesBurned ?? 0;
          minsByDay[idx] += e.durationMinutes;
        }
      }

      _days = List.generate(
        7,
        (i) => DailyConsumption(
          date: start.add(Duration(days: i)),
          caloriesIn: calInByDay[i],
          waterMl: waterByDay[i],
          caloriesOut: calOutByDay[i],
          exerciseMinutes: minsByDay[i],
        ),
      );
    }, fallbackError: 'Không thể tải thống kê tuần');
  }

  Future<void> previousWeek(String userId) {
    return loadWeek(
      userId,
      weekStart: _weekStart.subtract(const Duration(days: 7)),
    );
  }

  Future<void> nextWeek(String userId) {
    if (!canGoNextWeek) return Future.value();
    return loadWeek(
      userId,
      weekStart: _weekStart.add(const Duration(days: 7)),
    );
  }
}
