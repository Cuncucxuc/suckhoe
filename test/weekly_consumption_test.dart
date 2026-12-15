import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suckhoe/data/repositories/health_repository.dart';
import 'package:suckhoe/models/exercise_model.dart';
import 'package:suckhoe/models/meal_model.dart';
import 'package:suckhoe/models/water_intake_model.dart';
import 'package:suckhoe/viewmodels/auth_viewmodel.dart';
import 'package:suckhoe/viewmodels/weekly_stats_viewmodel.dart';
import 'package:suckhoe/views/activity/widgets/weekly_consumption_card.dart';

class _FakeWeeklyHealthRepository extends HealthRepository {
  final List<MealModel> meals;
  final List<WaterIntakeModel> waters;
  final List<ExerciseModel> exercises;

  _FakeWeeklyHealthRepository({
    this.meals = const [],
    this.waters = const [],
    this.exercises = const [],
  });

  @override
  Future<List<MealModel>> getMealsInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    return meals
        .where((m) => !m.eatenAt.isBefore(start) && m.eatenAt.isBefore(end))
        .toList();
  }

  @override
  Future<List<WaterIntakeModel>> getWaterIntakeInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    return waters
        .where((w) => !w.loggedAt.isBefore(start) && w.loggedAt.isBefore(end))
        .toList();
  }

  @override
  Future<List<ExerciseModel>> getExercisesInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    return exercises
        .where((e) => !e.exercisedAt.isBefore(start) && e.exercisedAt.isBefore(end))
        .toList();
  }
}

DateTime _currentMonday() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return today.subtract(Duration(days: today.weekday - 1));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('WeeklyStatsViewModel Unit Tests', () {
    test('Tổng hợp đúng calo nạp, nước uống và vận động theo từng ngày T2 -> CN', () async {
      final monday = _currentMonday();
      final wednesday = monday.add(const Duration(days: 2));
      final sunday = monday.add(const Duration(days: 6));
      final lastWeekDay = monday.subtract(const Duration(days: 3));

      final repo = _FakeWeeklyHealthRepository(
        meals: [
          MealModel(
            id: 'm1',
            profileId: 'p1',
            userId: 'u1',
            name: 'Phở bò',
            mealType: 'breakfast',
            calories: 500,
            eatenAt: monday.add(const Duration(hours: 8)),
            createdAt: monday,
          ),
          MealModel(
            id: 'm2',
            profileId: 'p1',
            userId: 'u1',
            name: 'Cơm gà',
            mealType: 'lunch',
            calories: 700,
            eatenAt: monday.add(const Duration(hours: 12)),
            createdAt: monday,
          ),
          MealModel(
            id: 'm3',
            profileId: 'p1',
            userId: 'u1',
            name: 'Bún chả',
            mealType: 'dinner',
            calories: 650,
            eatenAt: wednesday.add(const Duration(hours: 19)),
            createdAt: wednesday,
          ),
          MealModel(
            id: 'm_old',
            profileId: 'p1',
            userId: 'u1',
            name: 'Tuần trước',
            mealType: 'lunch',
            calories: 999,
            eatenAt: lastWeekDay,
            createdAt: lastWeekDay,
          ),
        ],
        waters: [
          WaterIntakeModel(
            id: 'w1',
            profileId: 'p1',
            userId: 'u1',
            amountMl: 500,
            loggedAt: monday.add(const Duration(hours: 9)),
            createdAt: monday,
          ),
          WaterIntakeModel(
            id: 'w2',
            profileId: 'p1',
            userId: 'u1',
            amountMl: 1250,
            loggedAt: sunday.add(const Duration(hours: 15)),
            createdAt: sunday,
          ),
        ],
        exercises: [
          ExerciseModel(
            id: 'e1',
            profileId: 'p1',
            userId: 'u1',
            name: 'Chạy bộ',
            category: 'cardio',
            durationMinutes: 30,
            caloriesBurned: 280,
            exercisedAt: wednesday.add(const Duration(hours: 17)),
            createdAt: wednesday,
          ),
          ExerciseModel(
            id: 'e2',
            profileId: 'p1',
            userId: 'u1',
            name: 'Đạp xe',
            category: 'cardio',
            durationMinutes: 20,
            caloriesBurned: 140,
            exercisedAt: sunday.add(const Duration(hours: 7)),
            createdAt: sunday,
          ),
        ],
      );

      final vm = WeeklyStatsViewModel(repository: repo);
      await vm.loadWeek('u1');

      expect(vm.days.length, 7);
      expect(vm.days[0].caloriesIn, 1200);
      expect(vm.days[0].waterMl, 500);
      expect(vm.days[2].caloriesIn, 650);
      expect(vm.days[2].caloriesOut, 280);
      expect(vm.days[2].exerciseMinutes, 30);
      expect(vm.days[6].waterMl, 1250);
      expect(vm.days[6].caloriesOut, 140);

      expect(vm.totalCaloriesIn, 1850);
      expect(vm.totalWaterMl, 1750);
      expect(vm.totalCaloriesOut, 420);
      expect(vm.totalExerciseMinutes, 50);
      expect(vm.avgWaterMl, 250);
      expect(vm.avgCaloriesOut, 60);
    });

    test('Chuyển tuần trước / tuần sau và chọn ngày hoạt động chính xác', () async {
      final monday = _currentMonday();
      final lastWeekMonday = monday.subtract(const Duration(days: 7));

      final repo = _FakeWeeklyHealthRepository(
        meals: [
          MealModel(
            id: 'm_prev',
            profileId: 'p1',
            userId: 'u1',
            name: 'Bữa tuần trước',
            mealType: 'lunch',
            calories: 800,
            eatenAt: lastWeekMonday.add(const Duration(hours: 12)),
            createdAt: lastWeekMonday,
          ),
        ],
      );

      final vm = WeeklyStatsViewModel(repository: repo);
      await vm.loadWeek('u1');

      expect(vm.isCurrentWeek, isTrue);
      expect(vm.canGoNextWeek, isFalse);
      expect(vm.totalCaloriesIn, 0);

      vm.selectDay(3);
      expect(vm.selectedDayIndex, 3);
      vm.selectDay(99);
      expect(vm.selectedDayIndex, 3);

      await vm.previousWeek('u1');
      expect(vm.isCurrentWeek, isFalse);
      expect(vm.canGoNextWeek, isTrue);
      expect(vm.totalCaloriesIn, 800);
      expect(vm.days[0].caloriesIn, 800);

      await vm.nextWeek('u1');
      expect(vm.isCurrentWeek, isTrue);
      expect(vm.canGoNextWeek, isFalse);
      expect(vm.totalCaloriesIn, 0);
    });
  });

  group('WeeklyConsumptionCard Widget Tests', () {
    testWidgets('Hiển thị đủ 3 chỉ số và chuyển tab Calo nạp / Nước uống / Vận động', (tester) async {
      final monday = _currentMonday();
      final repo = _FakeWeeklyHealthRepository(
        meals: [
          MealModel(
            id: 'm1',
            profileId: 'p1',
            userId: 'u1',
            name: 'Cơm trưa',
            mealType: 'lunch',
            calories: 1400,
            eatenAt: monday.add(const Duration(hours: 12)),
            createdAt: monday,
          ),
        ],
        waters: [
          WaterIntakeModel(
            id: 'w1',
            profileId: 'p1',
            userId: 'u1',
            amountMl: 1750,
            loggedAt: monday.add(const Duration(hours: 10)),
            createdAt: monday,
          ),
        ],
        exercises: [
          ExerciseModel(
            id: 'e1',
            profileId: 'p1',
            userId: 'u1',
            name: 'Chạy bộ',
            category: 'cardio',
            durationMinutes: 35,
            caloriesBurned: 420,
            exercisedAt: monday.add(const Duration(hours: 18)),
            createdAt: monday,
          ),
        ],
      );

      final weeklyVm = WeeklyStatsViewModel(repository: repo);
      await weeklyVm.loadWeek('u1');
      weeklyVm.selectDay(0);

      final authVm = AuthViewModel(autoInit: false);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthViewModel>.value(value: authVm),
            ChangeNotifierProvider<WeeklyStatsViewModel>.value(value: weeklyVm),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: WeeklyConsumptionCard(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mức tiêu thụ trong tuần'), findsOneWidget);
      expect(find.text('1400 kcal'), findsWidgets);
      expect(find.text('1750 ml'), findsOneWidget);
      expect(find.text('420 kcal'), findsOneWidget);
      expect(find.text('35 phút'), findsOneWidget);

      await tester.tap(find.text('Nước uống').first);
      await tester.pumpAndSettle();
      expect(find.text('250 ml/ngày'), findsOneWidget);

      await tester.tap(find.text('Vận động').first);
      await tester.pumpAndSettle();
      expect(find.text('60 kcal/ngày'), findsOneWidget);

      authVm.dispose();
    });
  });
}
