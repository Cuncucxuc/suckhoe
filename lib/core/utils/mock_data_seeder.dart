import 'dart:math';
import '../../models/health_profile_model.dart';
import '../../models/health_record_model.dart';
import '../../models/water_intake_model.dart';
import '../../models/exercise_model.dart';
import '../../data/services/firestore_service.dart';

class MockDataSeeder {
  static final FirestoreService _service = FirestoreService();

  static final List<String> _ho = ['Nguyễn', 'Trần', 'Lê', 'Phạm', 'Hoàng', 'Vũ', 'Võ', 'Đặng', 'Bùi', 'Đỗ', 'Hồ', 'Ngô', 'Dương', 'Lý'];
  static final List<String> _demNam = ['Văn', 'Đức', 'Hữu', 'Minh', 'Thành', 'Quốc', 'Gia', 'Bảo'];
  static final List<String> _tenNam = ['An', 'Bình', 'Cường', 'Dũng', 'Đức', 'Hải', 'Huy', 'Khoa', 'Long', 'Minh', 'Nam', 'Phong', 'Quân', 'Sơn', 'Thắng', 'Tùng', 'Việt'];
  static final List<String> _demNu = ['Thị', 'Ngọc', 'Phương', 'Mai', 'Thanh', 'Khánh', 'Như', 'Hồng'];
  static final List<String> _tenNu = ['Anh', 'Chi', 'Dung', 'Hà', 'Hương', 'Lan', 'Linh', 'Mai', 'Ngọc', 'Nhi', 'Phương', 'Quỳnh', 'Thảo', 'Trang', 'Vy', 'Yến'];
  static final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
  static final List<String> _relationships = ['self', 'parent', 'child', 'spouse', 'sibling'];

  static List<HealthProfileModel> generate50Profiles(String userId) {
    final rand = Random(42);
    final List<HealthProfileModel> list = [];

    for (int i = 1; i <= 50; i++) {
      final isMale = rand.nextBool();
      final ho = _ho[rand.nextInt(_ho.length)];
      final dem = isMale ? _demNam[rand.nextInt(_demNam.length)] : _demNu[rand.nextInt(_demNu.length)];
      final ten = isMale ? _tenNam[rand.nextInt(_tenNam.length)] : _tenNu[rand.nextInt(_tenNu.length)];
      final fullName = '$ho $dem $ten';

      final birthYear = 1950 + rand.nextInt(55);
      final birthMonth = 1 + rand.nextInt(12);
      final birthDay = 1 + rand.nextInt(28);
      final height = (isMale ? (160 + rand.nextInt(25)) : (150 + rand.nextInt(20))).toDouble();
      final weight = (isMale ? (55 + rand.nextInt(35)) : (45 + rand.nextInt(30))).toDouble();

      list.add(
        HealthProfileModel(
          id: 'test_profile_$i',
          userId: userId,
          fullName: fullName,
          gender: isMale ? 'male' : 'female',
          dateOfBirth: DateTime(birthYear, birthMonth, birthDay),
          height: height,
          weight: weight,
          bloodType: _bloodTypes[rand.nextInt(_bloodTypes.length)],
          relationship: _relationships[rand.nextInt(_relationships.length)],
          isDefault: i == 1,
          createdAt: DateTime.now().subtract(Duration(days: 50 - i)),
          updatedAt: DateTime.now(),
        ),
      );
    }
    return list;
  }

  static Future<void> seedAllTestData(String userId) async {
    final rand = Random(42);
    final profiles = generate50Profiles(userId);

    for (final p in profiles) {
      await _service.addHealthProfile(p);
    }

    final pId = profiles.first.id;

    for (int i = 1; i <= 40; i++) {
      final date = DateTime.now().subtract(Duration(days: 40 - i));
      await _service.addHealthRecord(
        HealthRecordModel(
          id: 'test_rec_$i',
          profileId: pId,
          userId: userId,
          weight: 60.0 + (rand.nextDouble() * 5 - 2.5),
          systolicBP: 110 + rand.nextInt(30),
          diastolicBP: 70 + rand.nextInt(20),
          heartRate: 65 + rand.nextInt(25),
          bloodSugar: 4.8 + rand.nextDouble() * 2.0,
          temperature: 36.4 + rand.nextDouble() * 0.8,
          oxygenSaturation: 97.0 + rand.nextInt(3),
          recordedAt: date,
          createdAt: date,
        ),
      );
    }

    for (int i = 1; i <= 30; i++) {
      final date = DateTime.now().subtract(Duration(days: i % 10, hours: i % 12));
      await _service.addWaterIntake(
        WaterIntakeModel(
          id: 'test_water_$i',
          profileId: pId,
          userId: userId,
          amountMl: [200, 250, 300, 400, 500][rand.nextInt(5)],
          drinkType: 'water',
          loggedAt: date,
          createdAt: date,
        ),
      );
    }

    final exercises = ['Chạy bộ buổi sáng', 'Tập Gym ngực - vai', 'Đạp xe công viên', 'Yoga thư giãn', 'Bơi lội'];
    final categories = ['cardio', 'strength', 'cardio', 'flexibility', 'sports'];
    for (int i = 1; i <= 30; i++) {
      final idx = rand.nextInt(exercises.length);
      final date = DateTime.now().subtract(Duration(days: i % 15, hours: i % 8));
      await _service.addExercise(
        ExerciseModel(
          id: 'test_ex_$i',
          profileId: pId,
          userId: userId,
          name: exercises[idx],
          category: categories[idx],
          durationMinutes: 20 + rand.nextInt(40),
          caloriesBurned: 150 + rand.nextInt(250),
          intensity: ['low', 'medium', 'high'][rand.nextInt(3)],
          exercisedAt: date,
          createdAt: date,
        ),
      );
    }
  }
}
