import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suckhoe/data/repositories/chat_repository.dart';
import 'package:suckhoe/data/repositories/health_repository.dart';
import 'package:suckhoe/models/meal_analysis_model.dart';
import 'package:suckhoe/models/exercise_model.dart';
import 'package:suckhoe/models/health_profile_model.dart';
import 'package:suckhoe/models/meal_model.dart';
import 'package:suckhoe/models/water_intake_model.dart';
import 'package:suckhoe/viewmodels/exercise_viewmodel.dart';
import 'package:suckhoe/viewmodels/health_profile_viewmodel.dart';
import 'package:suckhoe/viewmodels/meal_viewmodel.dart';
import 'package:suckhoe/viewmodels/water_intake_viewmodel.dart';

class _FakeHealthRepository extends HealthRepository {
  final List<HealthProfileModel> _profiles = [];
  final List<WaterIntakeModel> _waters = [];
  final List<ExerciseModel> _exercises = [];
  final List<MealModel> _meals = [];

  @override
  Future<List<HealthProfileModel>> getHealthProfiles(String userId) async =>
      List.from(_profiles);

  @override
  Future<HealthProfileModel> addHealthProfile(HealthProfileModel profile) async {
    _profiles.add(profile);
    return profile;
  }

  @override
  Future<void> deleteHealthProfile(String profileId) async {
    _profiles.removeWhere((p) => p.id == profileId);
  }

  @override
  Future<List<WaterIntakeModel>> getWaterIntake(String userId, DateTime date) async =>
      List.from(_waters);

  @override
  Future<WaterIntakeModel> addWaterIntake(WaterIntakeModel water) async {
    _waters.add(water);
    return water;
  }

  @override
  Future<void> deleteWaterIntake(String id) async {
    _waters.removeWhere((w) => w.id == id);
  }

  @override
  Future<List<ExerciseModel>> getExercises(String userId, {DateTime? date}) async =>
      List.from(_exercises);

  @override
  Future<ExerciseModel> addExercise(ExerciseModel exercise) async {
    _exercises.add(exercise);
    return exercise;
  }

  @override
  Future<List<MealModel>> getMeals(String userId, DateTime date) async =>
      List.from(_meals);

  @override
  Future<MealModel> addMeal(MealModel meal) async {
    _meals.add(meal);
    return meal;
  }
}

class _FakeChatRepository extends ChatRepository {
  @override
  Future<MealAnalysisResult> analyzeMealImage(
    Uint8List imageBytes, {
    String mimeType = 'image/jpeg',
  }) async {
    return MealAnalysisResult(
      foodName: 'Phở bò tái',
      calories: 450,
      protein: 28,
      carbs: 55,
      fat: 12,
      details: 'Phở bò tái chín',
      advice: 'Cân bằng dinh dưỡng',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('MVVM ViewModel Tests (Dependency Injection)', () {
    test('HealthProfileViewModel thêm và chọn hồ sơ mặc định', () async {
      final repo = _FakeHealthRepository();
      final vm = HealthProfileViewModel(repository: repo);

      final profile = HealthProfileModel(
        id: 'p1',
        userId: 'u1',
        fullName: 'Hà Thị Thảo Nguyên',
        gender: 'female',
        dateOfBirth: DateTime(2004, 1, 1),
        height: 160,
        weight: 50,
        bloodType: 'O+',
        isDefault: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await vm.addProfile(profile);
      expect(vm.profiles.length, 1);
      expect(vm.selectedProfile?.fullName, 'Hà Thị Thảo Nguyên');
      expect(vm.isLoading, isFalse);
      expect(vm.hasError, isFalse);
    });

    test('WaterIntakeViewModel tính tổng nước và tiến độ chính xác', () async {
      final repo = _FakeHealthRepository();
      final vm = WaterIntakeViewModel(repository: repo);
      vm.setDailyGoal(2000);

      await vm.addEntry(WaterIntakeModel(
        id: 'w1',
        profileId: 'p1',
        userId: 'u1',
        amountMl: 500,
        loggedAt: DateTime.now(),
        createdAt: DateTime.now(),
      ));
      await vm.addEntry(WaterIntakeModel(
        id: 'w2',
        profileId: 'p1',
        userId: 'u1',
        amountMl: 500,
        loggedAt: DateTime.now(),
        createdAt: DateTime.now(),
      ));

      expect(vm.totalMlToday, 1000);
      expect(vm.progressPercent, closeTo(0.5, 0.001));
    });

    test('ExerciseViewModel tính tổng thời gian & calo tiêu thụ', () async {
      final repo = _FakeHealthRepository();
      final vm = ExerciseViewModel(repository: repo);

      await vm.addExercise(ExerciseModel(
        id: 'e1',
        profileId: 'p1',
        userId: 'u1',
        name: 'Chạy bộ',
        category: 'cardio',
        durationMinutes: 30,
        caloriesBurned: 250,
        exercisedAt: DateTime.now(),
        createdAt: DateTime.now(),
      ));

      expect(vm.totalMinutesToday, 30);
      expect(vm.totalCaloriesToday, 250);
    });

    test('MealViewModel phân tích ảnh món ăn AI và lưu calo', () async {
      final healthRepo = _FakeHealthRepository();
      final chatRepo = _FakeChatRepository();
      final vm = MealViewModel(
        healthRepository: healthRepo,
        chatRepository: chatRepo,
      );

      final result = await vm.analyzeMealImage(Uint8List.fromList([1, 2, 3]));
      expect(result, isNotNull);
      expect(result!.foodName, 'Phở bò tái');
      expect(result.calories, 450);

      await vm.addMeal(MealModel(
        id: 'm1',
        profileId: 'p1',
        userId: 'u1',
        name: result.foodName,
        mealType: 'breakfast',
        calories: result.calories,
        eatenAt: DateTime.now(),
        createdAt: DateTime.now(),
      ));
      expect(vm.totalCaloriesToday, 450);
    });
  });
}
