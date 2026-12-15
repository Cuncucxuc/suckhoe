import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../models/family_model.dart';
import '../../models/family_reminder_model.dart';
import '../../models/user_model.dart';

class FamilyService {
  static const String _collection = 'families';
  static const String _remindersCollection = 'familyReminders';
  static const String _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final Uuid _uuid = const Uuid();
  final Random _random = Random.secure();

  FirebaseFirestore? get _db {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  String _generateInviteCode() {
    return List.generate(
      6,
      (_) => _codeChars[_random.nextInt(_codeChars.length)],
    ).join();
  }

  Future<void> _saveLocalFamily(String uid, FamilyModel? family) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (family == null) {
        await prefs.remove('family_$uid');
      } else {
        await prefs.setString('family_$uid', jsonEncode(family.toMap()));
      }
    } catch (_) {}
  }

  Future<FamilyModel?> _loadLocalFamily(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString('family_$uid');
      if (str != null) {
        return FamilyModel.fromMap(Map<String, dynamic>.from(jsonDecode(str)));
      }
    } catch (_) {}
    return null;
  }

  Future<FamilyModel?> getUserFamily(String uid) async {
    try {
      if (_db != null) {
        final snap = await _db!
            .collection(_collection)
            .where('memberIds', arrayContains: uid)
            .limit(1)
            .get()
            .timeout(const Duration(seconds: 5));
        if (snap.docs.isNotEmpty) {
          final family = FamilyModel.fromMap(snap.docs.first.data());
          await _saveLocalFamily(uid, family);
          return family;
        }
        await _saveLocalFamily(uid, null);
        return null;
      }
    } catch (_) {}

    return _loadLocalFamily(uid);
  }

  Future<FamilyModel> createFamily({
    required String name,
    required UserModel owner,
  }) async {
    if (_db == null) {
      throw Exception('Firebase chưa sẵn sàng. Vui lòng kiểm tra kết nối mạng.');
    }

    final existing = await getUserFamily(owner.uid);
    if (existing != null) {
      return existing;
    }

    final id = _uuid.v4();
    final now = DateTime.now();
    final code = _generateInviteCode();

    final ownerMember = FamilyMemberModel(
      uid: owner.uid,
      fullName: owner.fullName,
      email: owner.email,
      role: 'parent',
      joinedAt: now,
    );

    final family = FamilyModel(
      id: id,
      name: name.trim().isEmpty ? 'Gia đình của tôi' : name.trim(),
      inviteCode: code,
      ownerId: owner.uid,
      memberIds: [owner.uid],
      members: [ownerMember],
      createdAt: now,
    );

    await _db!.collection(_collection).doc(id).set(family.toMap());
    await _saveLocalFamily(owner.uid, family);
    return family;
  }

  Future<FamilyModel> joinFamilyByCode({
    required String inviteCode,
    required UserModel user,
    String role = 'child',
  }) async {
    if (_db == null) {
      throw Exception('Firebase chưa sẵn sàng. Vui lòng kiểm tra kết nối mạng.');
    }

    final normalized = inviteCode.trim().toUpperCase();
    if (normalized.length != 6) {
      throw Exception('Mã nhóm phải gồm đúng 6 ký tự.');
    }

    final snap = await _db!
        .collection(_collection)
        .where('inviteCode', isEqualTo: normalized)
        .limit(1)
        .get()
        .timeout(const Duration(seconds: 5));

    if (snap.docs.isEmpty) {
      throw Exception('Không tìm thấy nhóm gia đình với mã "$normalized".');
    }

    final docRef = snap.docs.first.reference;
    final family = FamilyModel.fromMap(snap.docs.first.data());

    if (family.memberIds.contains(user.uid)) {
      await _saveLocalFamily(user.uid, family);
      return family;
    }

    final newMember = FamilyMemberModel(
      uid: user.uid,
      fullName: user.fullName,
      email: user.email,
      role: role,
      joinedAt: DateTime.now(),
    );

    final updated = family.copyWith(
      memberIds: [...family.memberIds, user.uid],
      members: [...family.members, newMember],
    );

    await docRef.update({
      'memberIds': updated.memberIds,
      'members': updated.members.map((m) => m.toMap()).toList(),
    });

    await _saveLocalFamily(user.uid, updated);
    return updated;
  }

  Future<FamilyModel> regenerateInviteCode(FamilyModel family) async {
    if (_db == null) {
      throw Exception('Firebase chưa sẵn sàng.');
    }
    final newCode = _generateInviteCode();
    await _db!.collection(_collection).doc(family.id).update({
      'inviteCode': newCode,
    });
    return family.copyWith(inviteCode: newCode);
  }

  Future<FamilyModel?> removeMember({
    required FamilyModel family,
    required String memberUid,
  }) async {
    if (_db == null) {
      throw Exception('Firebase chưa sẵn sàng.');
    }

    final remainingMembers = family.members.where((m) => m.uid != memberUid).toList();
    final remainingIds = family.memberIds.where((id) => id != memberUid).toList();

    if (remainingIds.isEmpty) {
      await _db!.collection(_collection).doc(family.id).delete();
      await _saveLocalFamily(memberUid, null);
      return null;
    }

    final nextOwnerId = family.ownerId == memberUid ? remainingIds.first : family.ownerId;
    final updated = family.copyWith(
      ownerId: nextOwnerId,
      memberIds: remainingIds,
      members: remainingMembers,
    );

    await _db!.collection(_collection).doc(family.id).update({
      'ownerId': updated.ownerId,
      'memberIds': updated.memberIds,
      'members': updated.members.map((m) => m.toMap()).toList(),
    });

    await _saveLocalFamily(memberUid, null);
    return updated;
  }

  Future<FamilyReminderModel> sendFamilyReminder({
    required String familyId,
    required String fromUid,
    required String fromName,
    required String toUid,
    required String type,
    required String message,
  }) async {
    if (_db == null) {
      throw Exception('Firebase chưa sẵn sàng.');
    }
    final id = _uuid.v4();
    final reminder = FamilyReminderModel(
      id: id,
      familyId: familyId,
      fromUid: fromUid,
      fromName: fromName,
      toUid: toUid,
      type: type,
      message: message.trim(),
      isDone: false,
      createdAt: DateTime.now(),
    );
    await _db!.collection(_remindersCollection).doc(id).set(reminder.toMap());
    return reminder;
  }

  Stream<List<FamilyReminderModel>> watchRemindersForUser(
    String toUid, {
    bool onlyPending = false,
  }) {
    if (_db == null) return const Stream.empty();
    return _db!
        .collection(_remindersCollection)
        .where('toUid', isEqualTo: toUid)
        .snapshots()
        .map((snap) {
      var list = snap.docs
          .map((d) => FamilyReminderModel.fromMap(d.data()))
          .toList();
      if (onlyPending) {
        list = list.where((r) => !r.isDone).toList();
      }
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> markReminderDone(String reminderId) async {
    if (_db == null) return;
    await _db!.collection(_remindersCollection).doc(reminderId).update({
      'isDone': true,
      'completedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteFamilyReminder(String reminderId) async {
    if (_db == null) return;
    await _db!.collection(_remindersCollection).doc(reminderId).delete();
  }
}
