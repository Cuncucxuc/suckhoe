import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suckhoe/data/repositories/family_repository.dart';
import 'package:suckhoe/models/family_model.dart';
import 'package:suckhoe/models/family_reminder_model.dart';
import 'package:suckhoe/models/user_model.dart';
import 'package:suckhoe/viewmodels/auth_viewmodel.dart';
import 'package:suckhoe/viewmodels/family_viewmodel.dart';
import 'package:suckhoe/views/family/screens/family_screen.dart';

class _FakeFamilyRepository extends FamilyRepository {
  FamilyModel? _stored;
  int _codeCounter = 1;
  final List<FamilyReminderModel> _reminders = [];
  final StreamController<List<FamilyReminderModel>> _reminderCtrl =
      StreamController<List<FamilyReminderModel>>.broadcast();

  @override
  Future<FamilyModel?> getUserFamily(String uid) async {
    if (_stored != null && _stored!.memberIds.contains(uid)) {
      return _stored;
    }
    return null;
  }

  @override
  Future<FamilyModel> createFamily({
    required String name,
    required UserModel owner,
  }) async {
    final now = DateTime.now();
    _stored = FamilyModel(
      id: 'fam_1',
      name: name,
      inviteCode: 'SK1234',
      ownerId: owner.uid,
      memberIds: [owner.uid],
      members: [
        FamilyMemberModel(
          uid: owner.uid,
          fullName: owner.fullName,
          email: owner.email,
          role: 'parent',
          joinedAt: now,
        ),
      ],
      createdAt: now,
    );
    return _stored!;
  }

  @override
  Future<FamilyModel> joinFamilyByCode({
    required String inviteCode,
    required UserModel user,
    String role = 'child',
  }) async {
    final normalized = inviteCode.trim().toUpperCase();
    if (_stored == null || _stored!.inviteCode != normalized) {
      throw Exception('Không tìm thấy nhóm gia đình với mã "$normalized".');
    }
    final member = FamilyMemberModel(
      uid: user.uid,
      fullName: user.fullName,
      email: user.email,
      role: role,
      joinedAt: DateTime.now(),
    );
    _stored = _stored!.copyWith(
      memberIds: [..._stored!.memberIds, user.uid],
      members: [..._stored!.members, member],
    );
    return _stored!;
  }

  @override
  Future<FamilyModel> regenerateInviteCode(FamilyModel family) async {
    _codeCounter++;
    _stored = family.copyWith(inviteCode: 'NEW00$_codeCounter');
    return _stored!;
  }

  @override
  Future<FamilyModel?> removeMember({
    required FamilyModel family,
    required String memberUid,
  }) async {
    final remaining = family.members.where((m) => m.uid != memberUid).toList();
    final ids = family.memberIds.where((id) => id != memberUid).toList();
    if (ids.isEmpty) {
      _stored = null;
      return null;
    }
    _stored = family.copyWith(memberIds: ids, members: remaining);
    return _stored;
  }

  @override
  Future<FamilyReminderModel> sendFamilyReminder({
    required String familyId,
    required String fromUid,
    required String fromName,
    required String toUid,
    required String type,
    required String message,
  }) async {
    final r = FamilyReminderModel(
      id: 'rem_${_reminders.length + 1}',
      familyId: familyId,
      fromUid: fromUid,
      fromName: fromName,
      toUid: toUid,
      type: type,
      message: message,
      isDone: false,
      createdAt: DateTime.now(),
    );
    _reminders.add(r);
    _reminderCtrl.add(
      _reminders.where((e) => e.toUid == toUid && !e.isDone).toList(),
    );
    return r;
  }

  @override
  Stream<List<FamilyReminderModel>> watchRemindersForUser(
    String toUid, {
    bool onlyPending = false,
  }) {
    return _reminderCtrl.stream.map((list) {
      var filtered = list.where((e) => e.toUid == toUid).toList();
      if (onlyPending) {
        filtered = filtered.where((e) => !e.isDone).toList();
      }
      return filtered;
    });
  }

  @override
  Future<void> markReminderDone(String reminderId) async {
    final idx = _reminders.indexWhere((r) => r.id == reminderId);
    if (idx >= 0) {
      _reminders[idx] = _reminders[idx].copyWith(
        isDone: true,
        completedAt: DateTime.now(),
      );
      final toUid = _reminders[idx].toUid;
      _reminderCtrl.add(
        _reminders.where((e) => e.toUid == toUid && !e.isDone).toList(),
      );
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final parentUser = UserModel(
    uid: 'parent_1',
    fullName: 'Nguyễn Văn Bố',
    email: 'bo@example.com',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final childUser = UserModel(
    uid: 'child_1',
    fullName: 'Nguyễn Minh An',
    email: 'an@example.com',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  group('FamilyViewModel Unit Tests', () {
    test('Tạo nhóm gia đình, tham gia bằng mã 6 ký tự, đổi mã và xóa thành viên', () async {
      final repo = _FakeFamilyRepository();
      final vm = FamilyViewModel(repository: repo);

      final created = await vm.createFamily(
        name: 'Gia đình nhà Nguyễn',
        owner: parentUser,
      );
      expect(created, isTrue);
      expect(vm.hasFamily, isTrue);
      expect(vm.family!.inviteCode, 'SK1234');
      expect(vm.isParent(parentUser.uid), isTrue);

      final invalidJoin = await vm.joinFamilyByCode(
        inviteCode: 'WRONG1',
        user: childUser,
      );
      expect(invalidJoin, isFalse);
      expect(vm.hasError, isTrue);

      final joined = await vm.joinFamilyByCode(
        inviteCode: ' sk1234 ',
        user: childUser,
        role: 'child',
      );
      expect(joined, isTrue);
      expect(vm.family!.members.length, 2);
      expect(vm.isParent(childUser.uid), isFalse);

      final regenerated = await vm.regenerateInviteCode();
      expect(regenerated, isTrue);
      expect(vm.family!.inviteCode, 'NEW002');

      final removed = await vm.removeMember(childUser.uid);
      expect(removed, isTrue);
      expect(vm.family!.members.length, 1);

      final left = await vm.leaveFamily(parentUser.uid);
      expect(left, isTrue);
      expect(vm.hasFamily, isFalse);
    });

    test('Phụ huynh gửi nhắc uống nước / thuốc và con nhận + xác nhận hoàn thành', () async {
      final repo = _FakeFamilyRepository();
      final parentVm = FamilyViewModel(repository: repo);
      final childVm = FamilyViewModel(repository: repo);

      await parentVm.createFamily(name: 'Gia đình nhà Nguyễn', owner: parentUser);
      childVm.startListeningIncomingReminders(childUser.uid);

      final sent = await parentVm.sendReminderToMember(
        sender: parentUser,
        toUid: childUser.uid,
        type: 'water',
        message: 'Con nhớ uống 1 ly nước 250ml nhé!',
      );
      expect(sent, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(childVm.incomingReminders.length, 1);
      expect(childVm.incomingReminders.first.type, 'water');

      await childVm.completeIncomingReminder(childVm.incomingReminders.first.id);
      expect(childVm.incomingReminders, isEmpty);

      parentVm.dispose();
      childVm.dispose();
    });
  });

  group('FamilyScreen Widget Tests', () {
    testWidgets('Hiển thị trạng thái chưa có nhóm và trạng thái đã có nhóm gia đình', (tester) async {
      final repo = _FakeFamilyRepository();
      final familyVm = FamilyViewModel(repository: repo);
      final authVm = AuthViewModel(autoInit: false);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthViewModel>.value(value: authVm),
            ChangeNotifierProvider<FamilyViewModel>.value(value: familyVm),
          ],
          child: const MaterialApp(home: FamilyScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Quản lý sức khỏe Gia đình'), findsOneWidget);
      expect(find.text('Tạo nhóm gia đình (Phụ huynh)'), findsOneWidget);
      expect(find.text('Tham gia bằng mã 6 ký tự'), findsOneWidget);

      await familyVm.createFamily(name: 'Gia đình nhà Nguyễn', owner: parentUser);
      await familyVm.joinFamilyByCode(
        inviteCode: 'SK1234',
        user: childUser,
        role: 'child',
      );
      await tester.pumpAndSettle();

      expect(find.text('Gia đình nhà Nguyễn'), findsOneWidget);
      expect(find.text('S K 1 2 3 4'), findsOneWidget);
      expect(find.text('Nguyễn Văn Bố'), findsOneWidget);
      expect(find.text('Nguyễn Minh An'), findsOneWidget);

      authVm.dispose();
    });
  });
}
