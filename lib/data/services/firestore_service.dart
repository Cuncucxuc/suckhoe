import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../models/health_profile_model.dart';
import '../../models/health_record_model.dart';
import '../../models/water_intake_model.dart';
import '../../models/exercise_model.dart';
import '../../models/meal_model.dart';
import '../../models/reminder_model.dart';
import '../../models/chat_message_model.dart';

class FirestoreService {
  FirebaseFirestore? get _db {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  final _uuid = const Uuid();

  Future<List<Map<String, dynamic>>> _loadLocalList(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString(key);
      if (str != null) {
        final List decoded = jsonDecode(str);
        return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _saveLocalList(String key, List<Map<String, dynamic>> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(list));
    } catch (_) {}
  }

  Future<List<HealthProfileModel>> getHealthProfiles(String userId) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection('healthProfiles')
            .where('userId', isEqualTo: userId)
            .get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => HealthProfileModel.fromMap(d.data())).toList();
        }
      }
    } catch (e) {
      debugPrint('Firestore profiles error: $e');
    }
    final list = await _loadLocalList('profiles_$userId');
    return list.map((m) => HealthProfileModel.fromMap(m)).toList();
  }

  Future<HealthProfileModel> addHealthProfile(HealthProfileModel profile) async {
    final id = profile.id.isNotEmpty ? profile.id : _uuid.v4();
    final newProfile = HealthProfileModel(
      id: id,
      userId: profile.userId,
      fullName: profile.fullName,
      gender: profile.gender,
      dateOfBirth: profile.dateOfBirth,
      height: profile.height,
      weight: profile.weight,
      bloodType: profile.bloodType,
      chronicDiseases: profile.chronicDiseases,
      allergies: profile.allergies,
      relationship: profile.relationship,
      emergencyContact: profile.emergencyContact,
      emergencyPhone: profile.emergencyPhone,
      isDefault: profile.isDefault,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    try {
      if (_db != null) {
        await _db!.collection('healthProfiles').doc(id).set(newProfile.toMap());
      }
    } catch (_) {}

    final list = await _loadLocalList('profiles_${profile.userId}');
    list.removeWhere((e) => e['id'] == id);
    list.add(newProfile.toMap());
    await _saveLocalList('profiles_${profile.userId}', list);

    return newProfile;
  }

  Future<void> updateHealthProfile(HealthProfileModel profile) async {
    try {
      if (_db != null) {
        await _db!.collection('healthProfiles').doc(profile.id).update(profile.toMap());
      }
    } catch (_) {}
    final list = await _loadLocalList('profiles_${profile.userId}');
    final idx = list.indexWhere((e) => e['id'] == profile.id);
    if (idx >= 0) {
      list[idx] = profile.toMap();
      await _saveLocalList('profiles_${profile.userId}', list);
    }
  }

  Future<void> deleteHealthProfile(String profileId) async {
    try {
      if (_db != null) {
        await _db!.collection('healthProfiles').doc(profileId).delete();
      }
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (key.startsWith('profiles_')) {
        final list = await _loadLocalList(key);
        list.removeWhere((e) => e['id'] == profileId);
        await _saveLocalList(key, list);
      }
    }
  }

  Future<List<HealthRecordModel>> getHealthRecords(String userId, {String? profileId, int limit = 50}) async {
    try {
      if (_db != null) {
        var query = _db!.collection('healthRecords').where('userId', isEqualTo: userId);
        if (profileId != null && profileId.isNotEmpty) {
          query = query.where('profileId', isEqualTo: profileId);
        }
        final snap = await query.limit(limit).get();
        if (snap.docs.isNotEmpty) {
          final list = snap.docs.map((d) => HealthRecordModel.fromMap(d.data())).toList();
          list.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
          return list;
        }
      }
    } catch (e) {
      debugPrint('Firestore healthRecords error: $e');
    }

    final list = await _loadLocalList('records_$userId');
    var records = list.map((m) => HealthRecordModel.fromMap(m)).toList();
    if (profileId != null && profileId.isNotEmpty) {
      records = records.where((r) => r.profileId == profileId).toList();
    }
    records.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return records;
  }

  Future<HealthRecordModel> addHealthRecord(HealthRecordModel record) async {
    final id = _uuid.v4();
    final map = record.toMap();
    map['id'] = id;
    try {
      if (_db != null) {
        await _db!.collection('healthRecords').doc(id).set(map);
      }
    } catch (_) {}

    final list = await _loadLocalList('records_${record.userId}');
    list.insert(0, map);
    await _saveLocalList('records_${record.userId}', list);

    return HealthRecordModel.fromMap(map);
  }

  Future<void> deleteHealthRecord(String recordId) async {
    try {
      if (_db != null) {
        await _db!.collection('healthRecords').doc(recordId).delete();
      }
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (key.startsWith('records_')) {
        final list = await _loadLocalList(key);
        list.removeWhere((e) => e['id'] == recordId);
        await _saveLocalList(key, list);
      }
    }
  }

  Future<List<WaterIntakeModel>> getWaterIntake(String userId, DateTime date) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection('waterIntake')
            .where('userId', isEqualTo: userId)
            .get();
        if (snap.docs.isNotEmpty) {
          final list = snap.docs.map((d) => WaterIntakeModel.fromMap(d.data())).toList();
          return list.where((item) =>
            item.loggedAt.year == date.year &&
            item.loggedAt.month == date.month &&
            item.loggedAt.day == date.day
          ).toList();
        }
      }
    } catch (_) {}

    final list = await _loadLocalList('water_$userId');
    final all = list.map((m) => WaterIntakeModel.fromMap(m)).toList();
    return all.where((item) =>
      item.loggedAt.year == date.year &&
      item.loggedAt.month == date.month &&
      item.loggedAt.day == date.day
    ).toList();
  }

  Future<List<WaterIntakeModel>> getWaterIntakeInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection('waterIntake')
            .where('userId', isEqualTo: userId)
            .get()
            .timeout(const Duration(seconds: 4));
        if (snap.docs.isNotEmpty) {
          return snap.docs
              .map((d) => WaterIntakeModel.fromMap(d.data()))
              .where((item) => !item.loggedAt.isBefore(start) && item.loggedAt.isBefore(end))
              .toList();
        }
      }
    } catch (_) {}

    final list = await _loadLocalList('water_$userId');
    return list
        .map((m) => WaterIntakeModel.fromMap(m))
        .where((item) => !item.loggedAt.isBefore(start) && item.loggedAt.isBefore(end))
        .toList();
  }

  Future<WaterIntakeModel> addWaterIntake(WaterIntakeModel water) async {
    final id = _uuid.v4();
    final map = water.toMap();
    map['id'] = id;
    try {
      if (_db != null) {
        await _db!.collection('waterIntake').doc(id).set(map);
      }
    } catch (_) {}

    final list = await _loadLocalList('water_${water.userId}');
    list.add(map);
    await _saveLocalList('water_${water.userId}', list);

    return WaterIntakeModel.fromMap(map);
  }

  Future<void> deleteWaterIntake(String id) async {
    try {
      if (_db != null) {
        await _db!.collection('waterIntake').doc(id).delete();
      }
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (key.startsWith('water_')) {
        final list = await _loadLocalList(key);
        list.removeWhere((e) => e['id'] == id);
        await _saveLocalList(key, list);
      }
    }
  }

  Future<List<ExerciseModel>> getExercises(String userId, {DateTime? date}) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection('exercises')
            .where('userId', isEqualTo: userId)
            .get()
            .timeout(const Duration(seconds: 4));
        if (snap.docs.isNotEmpty) {
          var list = snap.docs.map((d) => ExerciseModel.fromMap(d.data())).toList();
          if (date != null) {
            list = list.where((item) =>
              item.exercisedAt.year == date.year &&
              item.exercisedAt.month == date.month &&
              item.exercisedAt.day == date.day
            ).toList();
          }
          list.sort((a, b) => b.exercisedAt.compareTo(a.exercisedAt));
          return list;
        }
      }
    } catch (_) {}

    final list = await _loadLocalList('exercises_$userId');
    var exercises = list.map((m) => ExerciseModel.fromMap(m)).toList();
    if (date != null) {
      exercises = exercises.where((item) =>
        item.exercisedAt.year == date.year &&
        item.exercisedAt.month == date.month &&
        item.exercisedAt.day == date.day
      ).toList();
    }
    exercises.sort((a, b) => b.exercisedAt.compareTo(a.exercisedAt));
    return exercises;
  }

  Future<List<ExerciseModel>> getExercisesInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection('exercises')
            .where('userId', isEqualTo: userId)
            .get()
            .timeout(const Duration(seconds: 4));
        if (snap.docs.isNotEmpty) {
          return snap.docs
              .map((d) => ExerciseModel.fromMap(d.data()))
              .where((item) => !item.exercisedAt.isBefore(start) && item.exercisedAt.isBefore(end))
              .toList();
        }
      }
    } catch (_) {}

    final list = await _loadLocalList('exercises_$userId');
    return list
        .map((m) => ExerciseModel.fromMap(m))
        .where((item) => !item.exercisedAt.isBefore(start) && item.exercisedAt.isBefore(end))
        .toList();
  }

  Future<ExerciseModel> addExercise(ExerciseModel exercise) async {
    final id = _uuid.v4();
    final map = exercise.toMap();
    map['id'] = id;

    final list = await _loadLocalList('exercises_${exercise.userId}');
    list.insert(0, map);
    await _saveLocalList('exercises_${exercise.userId}', list);

    try {
      if (_db != null) {
        await _db!
            .collection('exercises')
            .doc(id)
            .set(map)
            .timeout(const Duration(seconds: 3));
      }
    } catch (_) {}

    return ExerciseModel.fromMap(map);
  }

  Future<void> deleteExercise(String id) async {
    try {
      if (_db != null) {
        await _db!.collection('exercises').doc(id).delete();
      }
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (key.startsWith('exercises_')) {
        final list = await _loadLocalList(key);
        list.removeWhere((e) => e['id'] == id);
        await _saveLocalList(key, list);
      }
    }
  }

  Future<List<MealModel>> getMeals(String userId, DateTime date) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection('meals')
            .where('userId', isEqualTo: userId)
            .get();
        if (snap.docs.isNotEmpty) {
          final list = snap.docs.map((d) => MealModel.fromMap(d.data())).toList();
          return list.where((item) =>
            item.eatenAt.year == date.year &&
            item.eatenAt.month == date.month &&
            item.eatenAt.day == date.day
          ).toList();
        }
      }
    } catch (_) {}

    final list = await _loadLocalList('meals_$userId');
    final all = list.map((m) => MealModel.fromMap(m)).toList();
    return all.where((item) =>
      item.eatenAt.year == date.year &&
      item.eatenAt.month == date.month &&
      item.eatenAt.day == date.day
    ).toList();
  }

  Future<List<MealModel>> getMealsInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection('meals')
            .where('userId', isEqualTo: userId)
            .get()
            .timeout(const Duration(seconds: 4));
        if (snap.docs.isNotEmpty) {
          return snap.docs
              .map((d) => MealModel.fromMap(d.data()))
              .where((item) => !item.eatenAt.isBefore(start) && item.eatenAt.isBefore(end))
              .toList();
        }
      }
    } catch (_) {}

    final list = await _loadLocalList('meals_$userId');
    return list
        .map((m) => MealModel.fromMap(m))
        .where((item) => !item.eatenAt.isBefore(start) && item.eatenAt.isBefore(end))
        .toList();
  }

  Future<MealModel> addMeal(MealModel meal) async {
    final id = _uuid.v4();
    final map = meal.toMap();
    map['id'] = id;
    try {
      if (_db != null) {
        await _db!.collection('meals').doc(id).set(map);
      }
    } catch (_) {}

    final list = await _loadLocalList('meals_${meal.userId}');
    list.add(map);
    await _saveLocalList('meals_${meal.userId}', list);

    return MealModel.fromMap(map);
  }

  Future<void> deleteMeal(String id) async {
    try {
      if (_db != null) {
        await _db!.collection('meals').doc(id).delete();
      }
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (key.startsWith('meals_')) {
        final list = await _loadLocalList(key);
        list.removeWhere((e) => e['id'] == id);
        await _saveLocalList(key, list);
      }
    }
  }

  Future<List<ReminderModel>> getReminders(String userId) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection('reminders')
            .where('userId', isEqualTo: userId)
            .get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => ReminderModel.fromMap(d.data())).toList();
        }
      }
    } catch (_) {}

    final list = await _loadLocalList('reminders_$userId');
    return list.map((m) => ReminderModel.fromMap(m)).toList();
  }

  Future<ReminderModel> addReminder(ReminderModel reminder) async {
    final id = _uuid.v4();
    final map = reminder.toMap();
    map['id'] = id;
    try {
      if (_db != null) {
        await _db!.collection('reminders').doc(id).set(map);
      }
    } catch (_) {}

    final list = await _loadLocalList('reminders_${reminder.userId}');
    list.add(map);
    await _saveLocalList('reminders_${reminder.userId}', list);

    return ReminderModel.fromMap(map);
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    try {
      if (_db != null) {
        await _db!.collection('reminders').doc(reminder.id).update(reminder.toMap());
      }
    } catch (_) {}
    final list = await _loadLocalList('reminders_${reminder.userId}');
    final idx = list.indexWhere((e) => e['id'] == reminder.id);
    if (idx >= 0) {
      list[idx] = reminder.toMap();
      await _saveLocalList('reminders_${reminder.userId}', list);
    }
  }

  Future<void> deleteReminder(String id) async {
    try {
      if (_db != null) {
        await _db!.collection('reminders').doc(id).delete();
      }
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (key.startsWith('reminders_')) {
        final list = await _loadLocalList(key);
        list.removeWhere((e) => e['id'] == id);
        await _saveLocalList(key, list);
      }
    }
  }

  Future<List<ChatMessageModel>> getChatMessages(String userId, {int limit = 50}) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection('chatMessages')
            .where('userId', isEqualTo: userId)
            .limit(limit)
            .get();
        if (snap.docs.isNotEmpty) {
          final list = snap.docs.map((d) => ChatMessageModel.fromMap(d.data())).toList();
          list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
          return list;
        }
      }
    } catch (_) {}

    final list = await _loadLocalList('chat_$userId');
    final msgs = list.map((m) => ChatMessageModel.fromMap(m)).toList();
    msgs.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return msgs;
  }

  Future<ChatMessageModel> addChatMessage(ChatMessageModel msg) async {
    final id = _uuid.v4();
    final map = msg.toMap();
    map['id'] = id;
    try {
      if (_db != null) {
        await _db!.collection('chatMessages').doc(id).set(map);
      }
    } catch (_) {}

    final list = await _loadLocalList('chat_${msg.userId}');
    list.add(map);
    await _saveLocalList('chat_${msg.userId}', list);

    return ChatMessageModel.fromMap(map);
  }

  Future<void> clearChatMessages(String userId) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection('chatMessages')
            .where('userId', isEqualTo: userId)
            .get();
        if (snap.docs.isNotEmpty) {
          final batch = _db!.batch();
          for (final doc in snap.docs) {
            batch.delete(doc.reference);
          }
          await batch.commit();
        }
      }
    } catch (e) {
      debugPrint('Firestore clearChatMessages error: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('chat_$userId');
    } catch (_) {}
  }
}
