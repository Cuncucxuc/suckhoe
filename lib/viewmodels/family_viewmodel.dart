import 'dart:async';
import '../core/base/base_view_model.dart';
import '../data/repositories/family_repository.dart';
import '../data/services/notification_service.dart';
import '../models/family_model.dart';
import '../models/family_reminder_model.dart';
import '../models/user_model.dart';

class FamilyViewModel extends BaseViewModel {
  final FamilyRepository _repository;

  FamilyModel? _family;
  List<FamilyReminderModel> _incomingReminders = [];
  StreamSubscription<List<FamilyReminderModel>>? _incomingSub;
  String? _listeningUid;
  final Set<String> _seenReminderIds = {};
  bool _initialIncomingLoaded = false;

  FamilyViewModel({FamilyRepository? repository})
      : _repository = repository ?? FamilyRepository();

  FamilyModel? get family => _family;
  bool get hasFamily => _family != null;
  List<FamilyReminderModel> get incomingReminders =>
      List.unmodifiable(_incomingReminders);

  bool isParent(String? uid) =>
      uid != null && (_family?.isParent(uid) ?? false);

  bool isOwner(String? uid) =>
      uid != null && _family?.ownerId == uid;

  Future<void> loadFamily(String uid) async {
    await runBusyFuture(() async {
      _family = await _repository.getUserFamily(uid);
    }, fallbackError: 'Không thể tải thông tin gia đình');
  }

  void startListeningIncomingReminders(String uid) {
    if (_listeningUid == uid && _incomingSub != null) return;
    _incomingSub?.cancel();
    _listeningUid = uid;
    _initialIncomingLoaded = false;
    _seenReminderIds.clear();

    _incomingSub = _repository
        .watchRemindersForUser(uid, onlyPending: true)
        .listen((list) {
      if (_initialIncomingLoaded) {
        for (final r in list) {
          if (!_seenReminderIds.contains(r.id)) {
            NotificationService.showImmediateNotification(
              title: '${r.fromName} · ${r.typeLabel}',
              body: r.message,
            );
          }
        }
      }
      _seenReminderIds
        ..clear()
        ..addAll(list.map((r) => r.id));
      _initialIncomingLoaded = true;
      _incomingReminders = list;
      safeNotifyListeners();
    }, onError: (_) {});
  }

  Stream<List<FamilyReminderModel>> watchRemindersForMember(String memberUid) =>
      _repository.watchRemindersForUser(memberUid);

  Future<bool> sendReminderToMember({
    required UserModel sender,
    required String toUid,
    required String type,
    required String message,
  }) async {
    if (_family == null) return false;
    final result = await runBusyFuture(() async {
      await _repository.sendFamilyReminder(
        familyId: _family!.id,
        fromUid: sender.uid,
        fromName: sender.fullName.isNotEmpty ? sender.fullName : sender.email,
        toUid: toUid,
        type: type,
        message: message,
      );
      return true;
    }, fallbackError: 'Không thể gửi lời nhắc');
    return result ?? false;
  }

  Future<void> completeIncomingReminder(String reminderId) async {
    _incomingReminders =
        _incomingReminders.where((r) => r.id != reminderId).toList();
    safeNotifyListeners();
    try {
      await _repository.markReminderDone(reminderId);
    } catch (_) {}
  }

  Future<void> deleteReminder(String reminderId) async {
    try {
      await _repository.deleteFamilyReminder(reminderId);
    } catch (_) {}
  }

  Future<bool> createFamily({
    required String name,
    required UserModel owner,
  }) async {
    final result = await runBusyFuture(() async {
      _family = await _repository.createFamily(name: name, owner: owner);
      return true;
    }, fallbackError: 'Không thể tạo nhóm gia đình');
    return result ?? false;
  }

  Future<bool> joinFamilyByCode({
    required String inviteCode,
    required UserModel user,
    String role = 'child',
  }) async {
    setLoading(true);
    clearError();
    try {
      _family = await _repository.joinFamilyByCode(
        inviteCode: inviteCode,
        user: user,
        role: role,
      );
      return true;
    } catch (e) {
      setError(e.toString().replaceAll('Exception:', '').trim());
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> regenerateInviteCode() async {
    if (_family == null) return false;
    final result = await runBusyFuture(() async {
      _family = await _repository.regenerateInviteCode(_family!);
      return true;
    }, fallbackError: 'Không thể đổi mã mời');
    return result ?? false;
  }

  Future<bool> removeMember(String memberUid) async {
    if (_family == null) return false;
    final result = await runBusyFuture(() async {
      _family = await _repository.removeMember(
        family: _family!,
        memberUid: memberUid,
      );
      return true;
    }, fallbackError: 'Không thể xóa thành viên');
    return result ?? false;
  }

  Future<bool> leaveFamily(String currentUid) async {
    if (_family == null) return false;
    final result = await runBusyFuture(() async {
      await _repository.removeMember(
        family: _family!,
        memberUid: currentUid,
      );
      _family = null;
      return true;
    }, fallbackError: 'Không thể rời nhóm gia đình');
    return result ?? false;
  }

  void clear() {
    _incomingSub?.cancel();
    _incomingSub = null;
    _listeningUid = null;
    _initialIncomingLoaded = false;
    _seenReminderIds.clear();
    _incomingReminders = [];
    _family = null;
    clearError();
    safeNotifyListeners();
  }

  @override
  void dispose() {
    _incomingSub?.cancel();
    super.dispose();
  }
}
