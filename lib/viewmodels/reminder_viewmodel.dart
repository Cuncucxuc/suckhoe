import '../core/base/base_view_model.dart';
import '../data/repositories/health_repository.dart';
import '../models/reminder_model.dart';

class ReminderViewModel extends BaseViewModel {
  final HealthRepository _repository;

  List<ReminderModel> _reminders = [];

  List<ReminderModel> get reminders => List.unmodifiable(_reminders);

  ReminderViewModel({HealthRepository? repository})
      : _repository = repository ?? HealthRepository();

  Future<void> loadReminders(String userId) async {
    await runBusyFuture(() async {
      _reminders = await _repository.getReminders(userId);
    }, fallbackError: 'Không thể tải danh sách nhắc nhở');
  }

  Future<void> addReminder(ReminderModel reminder) async {
    await runBusyFuture(() async {
      final added = await _repository.addReminder(reminder);
      _reminders.add(added);
    }, fallbackError: 'Không thể tạo nhắc nhở');
  }

  Future<void> toggleReminder(ReminderModel reminder) async {
    await runBusyFuture(() async {
      final updated = ReminderModel(
        id: reminder.id,
        userId: reminder.userId,
        title: reminder.title,
        description: reminder.description,
        type: reminder.type,
        time: reminder.time,
        repeatDays: reminder.repeatDays,
        isEnabled: !reminder.isEnabled,
        createdAt: reminder.createdAt,
      );
      await _repository.updateReminder(updated);
      final idx = _reminders.indexWhere((r) => r.id == reminder.id);
      if (idx >= 0) _reminders[idx] = updated;
    }, fallbackError: 'Không thể cập nhật trạng thái nhắc nhở');
  }

  Future<void> deleteReminder(String id) async {
    await runBusyFuture(() async {
      await _repository.deleteReminder(id);
      _reminders.removeWhere((r) => r.id == id);
    }, fallbackError: 'Không thể xóa nhắc nhở');
  }
}
