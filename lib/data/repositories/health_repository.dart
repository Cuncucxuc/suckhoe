import '../../models/exercise_model.dart';
import '../../models/health_profile_model.dart';
import '../../models/health_record_model.dart';
import '../../models/meal_model.dart';
import '../../models/reminder_model.dart';
import '../../models/water_intake_model.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class HealthRepository {
  final FirestoreService _firestoreService;

  HealthRepository({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  Future<List<HealthProfileModel>> getHealthProfiles(String userId) =>
      _firestoreService.getHealthProfiles(userId);

  Future<HealthProfileModel> addHealthProfile(HealthProfileModel profile) =>
      _firestoreService.addHealthProfile(profile);

  Future<void> updateHealthProfile(HealthProfileModel profile) =>
      _firestoreService.updateHealthProfile(profile);

  Future<void> deleteHealthProfile(String profileId) =>
      _firestoreService.deleteHealthProfile(profileId);

  Future<List<HealthRecordModel>> getHealthRecords(
    String userId, {
    String? profileId,
    int limit = 50,
  }) =>
      _firestoreService.getHealthRecords(
        userId,
        profileId: profileId,
        limit: limit,
      );

  Future<HealthRecordModel> addHealthRecord(HealthRecordModel record) =>
      _firestoreService.addHealthRecord(record);

  Future<void> deleteHealthRecord(String recordId) =>
      _firestoreService.deleteHealthRecord(recordId);

  Future<List<WaterIntakeModel>> getWaterIntake(String userId, DateTime date) =>
      _firestoreService.getWaterIntake(userId, date);

  Future<List<WaterIntakeModel>> getWaterIntakeInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) =>
      _firestoreService.getWaterIntakeInRange(userId, start, end);

  Future<WaterIntakeModel> addWaterIntake(WaterIntakeModel water) =>
      _firestoreService.addWaterIntake(water);

  Future<void> deleteWaterIntake(String id) =>
      _firestoreService.deleteWaterIntake(id);

  Future<List<ExerciseModel>> getExercises(String userId, {DateTime? date}) =>
      _firestoreService.getExercises(userId, date: date);

  Future<List<ExerciseModel>> getExercisesInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) =>
      _firestoreService.getExercisesInRange(userId, start, end);

  Future<ExerciseModel> addExercise(ExerciseModel exercise) =>
      _firestoreService.addExercise(exercise);

  Future<void> deleteExercise(String id) => _firestoreService.deleteExercise(id);

  Future<List<MealModel>> getMeals(String userId, DateTime date) =>
      _firestoreService.getMeals(userId, date);

  Future<List<MealModel>> getMealsInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) =>
      _firestoreService.getMealsInRange(userId, start, end);

  Future<MealModel> addMeal(MealModel meal) => _firestoreService.addMeal(meal);

  Future<void> deleteMeal(String id) => _firestoreService.deleteMeal(id);

  Future<List<ReminderModel>> getReminders(String userId) =>
      _firestoreService.getReminders(userId);

  Future<ReminderModel> addReminder(ReminderModel reminder) async {
    final added = await _firestoreService.addReminder(reminder);
    if (added.isEnabled) {
      await NotificationService.scheduleReminder(
        id: added.id.hashCode,
        title: added.title,
        body: added.description ?? 'Đã đến giờ ${added.title}',
        time: added.time,
        repeatDays: added.repeatDays,
      );
    }
    return added;
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    await _firestoreService.updateReminder(reminder);
    if (reminder.isEnabled) {
      await NotificationService.scheduleReminder(
        id: reminder.id.hashCode,
        title: reminder.title,
        body: reminder.description ?? 'Đã đến giờ ${reminder.title}',
        time: reminder.time,
        repeatDays: reminder.repeatDays,
      );
    } else {
      await NotificationService.cancelReminder(reminder.id.hashCode);
    }
  }

  Future<void> deleteReminder(String id) async {
    await _firestoreService.deleteReminder(id);
    await NotificationService.cancelReminder(id.hashCode);
  }
}
