import '../../models/family_model.dart';
import '../../models/family_reminder_model.dart';
import '../../models/user_model.dart';
import '../services/family_service.dart';

class FamilyRepository {
  final FamilyService _familyService;

  FamilyRepository({FamilyService? familyService})
      : _familyService = familyService ?? FamilyService();

  Future<FamilyModel?> getUserFamily(String uid) =>
      _familyService.getUserFamily(uid);

  Future<FamilyModel> createFamily({
    required String name,
    required UserModel owner,
  }) =>
      _familyService.createFamily(name: name, owner: owner);

  Future<FamilyModel> joinFamilyByCode({
    required String inviteCode,
    required UserModel user,
    String role = 'child',
  }) =>
      _familyService.joinFamilyByCode(
        inviteCode: inviteCode,
        user: user,
        role: role,
      );

  Future<FamilyModel> regenerateInviteCode(FamilyModel family) =>
      _familyService.regenerateInviteCode(family);

  Future<FamilyModel?> removeMember({
    required FamilyModel family,
    required String memberUid,
  }) =>
      _familyService.removeMember(family: family, memberUid: memberUid);

  Future<FamilyReminderModel> sendFamilyReminder({
    required String familyId,
    required String fromUid,
    required String fromName,
    required String toUid,
    required String type,
    required String message,
  }) =>
      _familyService.sendFamilyReminder(
        familyId: familyId,
        fromUid: fromUid,
        fromName: fromName,
        toUid: toUid,
        type: type,
        message: message,
      );

  Stream<List<FamilyReminderModel>> watchRemindersForUser(
    String toUid, {
    bool onlyPending = false,
  }) =>
      _familyService.watchRemindersForUser(toUid, onlyPending: onlyPending);

  Future<void> markReminderDone(String reminderId) =>
      _familyService.markReminderDone(reminderId);

  Future<void> deleteFamilyReminder(String reminderId) =>
      _familyService.deleteFamilyReminder(reminderId);
}
