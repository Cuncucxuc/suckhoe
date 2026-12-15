import 'package:flutter_test/flutter_test.dart';
import 'package:suckhoe/core/utils/health_calculator.dart';
import 'package:suckhoe/core/utils/validators.dart';
import 'package:suckhoe/models/user_model.dart';
import 'package:suckhoe/models/health_profile_model.dart';
import 'package:suckhoe/models/health_record_model.dart';
import 'package:suckhoe/models/water_intake_model.dart';
import 'package:suckhoe/models/exercise_model.dart';
import 'package:suckhoe/models/meal_model.dart';
import 'package:suckhoe/models/reminder_model.dart';

void main() {
  group('1. HealthCalculator Tests (Kiểm thử bộ tính toán y tế)', () {
    test('Tính chỉ số BMI chính xác', () {
      final bmi = HealthCalculator.calculateBMI(65, 170);
      expect(bmi, closeTo(22.49, 0.1));
      expect(HealthCalculator.formatBMI(bmi), '22.5');
      expect(HealthCalculator.getBMICategory(bmi), 'Bình thường');
    });

    test('Phân loại danh mục BMI chuẩn', () {
      expect(HealthCalculator.getBMICategory(17.5), 'Thiếu cân');
      expect(HealthCalculator.getBMICategory(21.0), 'Bình thường');
      expect(HealthCalculator.getBMICategory(24.0), 'Thừa cân');
      expect(HealthCalculator.getBMICategory(28.0), 'Béo phì độ I');
      expect(HealthCalculator.getBMICategory(32.0), 'Béo phì độ II');
    });

    test('Phân loại huyết áp và cảnh báo bất thường', () {
      expect(HealthCalculator.getBloodPressureCategory(115, 75), 'Bình thường');
      expect(HealthCalculator.getBloodPressureCategory(125, 75), 'Hơi cao');
      expect(HealthCalculator.getBloodPressureCategory(135, 85), 'Tăng huyết áp độ I');
      expect(HealthCalculator.getBloodPressureCategory(150, 95), 'Tăng huyết áp độ II');

      expect(HealthCalculator.isBloodPressureAlarming(120, 80), isFalse);
      expect(HealthCalculator.isBloodPressureAlarming(145, 92), isTrue);
      expect(HealthCalculator.isBloodPressureAlarming(85, 55), isTrue);
    });

    test('Tính lượng nước khuyến nghị hàng ngày', () {
      expect(HealthCalculator.getRecommendedWater(60), 2100);
    });

    test('Tính chỉ số trao đổi chất cơ bản BMR', () {
      final bmrMale = HealthCalculator.calculateBMR(70, 175, 25, 'male');
      expect(bmrMale, greaterThan(1600));

      final bmrFemale = HealthCalculator.calculateBMR(55, 160, 25, 'female');
      expect(bmrFemale, greaterThan(1300));
    });
  });

  group('2. Validators Tests (Kiểm thử ràng buộc nhập liệu)', () {
    test('Xác thực email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email('thanh@gmail.com'), isNull);
    });

    test('Xác thực độ dài mật khẩu', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123333'), isNull);
    });

    test('Xác thực khớp mật khẩu', () {
      expect(Validators.confirmPassword('123333', '123333'), isNull);
      expect(Validators.confirmPassword('123333', '888888'), isNotNull);
    });

    test('Xác thực số hợp lệ và khoảng giá trị', () {
      expect(Validators.number('abc'), isNotNull);
      expect(Validators.number('65.5', min: 20, max: 200), isNull);
      expect(Validators.number('15', min: 20), isNotNull);
    });
  });

  group('3. Models Serialization Tests (Kiểm thử mô hình dữ liệu)', () {
    test('UserModel mapping', () {
      final user = UserModel(
        uid: 'u123',
        fullName: 'Nguyễn Văn Thanh',
        email: 'thanh@gmail.com',
        createdAt: DateTime(2026, 11, 1),
        updatedAt: DateTime(2026, 11, 1),
      );
      final map = user.toMap();
      final parsed = UserModel.fromMap(map);
      expect(parsed.uid, 'u123');
      expect(parsed.fullName, 'Nguyễn Văn Thanh');
      expect(parsed.email, 'thanh@gmail.com');
    });

    test('HealthProfileModel BMI & Tuổi tính toán tự động', () {
      final profile = HealthProfileModel(
        id: 'p1',
        userId: 'u123',
        fullName: 'Hà Thị Thảo Nguyên',
        gender: 'female',
        dateOfBirth: DateTime(2004, 5, 15),
        height: 162,
        weight: 50,
        bloodType: 'B+',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      expect(profile.bmi, closeTo(19.05, 0.1));
      expect(profile.age, greaterThanOrEqualTo(20));

      final map = profile.toMap();
      final restored = HealthProfileModel.fromMap(map);
      expect(restored.fullName, 'Hà Thị Thảo Nguyên');
      expect(restored.bloodType, 'B+');
    });

    test('HealthRecordModel dữ liệu chỉ số cơ thể', () {
      final record = HealthRecordModel(
        id: 'rec_1',
        profileId: 'p1',
        userId: 'u123',
        weight: 50.5,
        systolicBP: 118,
        diastolicBP: 78,
        heartRate: 72,
        bloodSugar: 5.2,
        temperature: 36.6,
        oxygenSaturation: 99,
        recordedAt: DateTime.now(),
        createdAt: DateTime.now(),
      );
      final map = record.toMap();
      final restored = HealthRecordModel.fromMap(map);
      expect(restored.weight, 50.5);
      expect(restored.systolicBP, 118);
      expect(restored.heartRate, 72);
      expect(restored.oxygenSaturation, 99);
    });

    test('WaterIntake, Exercise, Meal, Reminder models', () {
      final water = WaterIntakeModel(
        id: 'w1', profileId: 'p1', userId: 'u123', amountMl: 250,
        loggedAt: DateTime.now(), createdAt: DateTime.now(),
      );
      expect(WaterIntakeModel.fromMap(water.toMap()).amountMl, 250);

      final exercise = ExerciseModel(
        id: 'e1', profileId: 'p1', userId: 'u123', name: 'Chạy bộ',
        category: 'cardio', durationMinutes: 30, caloriesBurned: 220,
        exercisedAt: DateTime.now(), createdAt: DateTime.now(),
      );
      expect(ExerciseModel.fromMap(exercise.toMap()).caloriesBurned, 220);

      final meal = MealModel(
        id: 'm1', profileId: 'p1', userId: 'u123', name: 'Phở gà',
        mealType: 'breakfast', calories: 420,
        eatenAt: DateTime.now(), createdAt: DateTime.now(),
      );
      expect(MealModel.fromMap(meal.toMap()).calories, 420);

      final reminder = ReminderModel(
        id: 'r1', userId: 'u123', title: 'Uống nước',
        type: 'water', time: '09:00', repeatDays: [0, 1, 2, 3, 4],
        createdAt: DateTime.now(),
      );
      expect(ReminderModel.fromMap(reminder.toMap()).title, 'Uống nước');
    });
  });
}
