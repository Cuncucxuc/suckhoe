import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/base/base_view_model.dart';
import '../core/utils/health_calculator.dart';
import '../data/repositories/health_repository.dart';
import '../data/services/notification_service.dart';
import '../models/water_intake_model.dart';

class WaterIntakeViewModel extends BaseViewModel {
  static const _prefGoalMl = 'water_daily_goal_ml';
  static const _prefIsCustomGoal = 'water_is_custom_goal';
  static const _prefReminderEnabled = 'water_reminder_enabled';
  static const _prefStartMinutes = 'water_start_minutes';
  static const _prefEndMinutes = 'water_end_minutes';
  static const _prefIntervalMinutes = 'water_interval_minutes';

  final HealthRepository _repository;

  List<WaterIntakeModel> _entries = [];
  DateTime _selectedDate = DateTime.now();
  int _dailyGoalMl = 2000;
  bool _isCustomGoal = false;
  double? _profileWeightKg;

  bool _reminderEnabled = true;
  int _startMinutes = 7 * 60;
  int _endMinutes = 21 * 60;
  int _intervalMinutes = 120;

  bool _activeReminderPrompt = false;
  DateTime? _snoozedUntil;
  Timer? _reminderTicker;

  List<WaterIntakeModel> get entries => List.unmodifiable(_entries);
  DateTime get selectedDate => _selectedDate;
  int get dailyGoalMl => _dailyGoalMl;
  bool get isCustomGoal => _isCustomGoal;
  double? get profileWeightKg => _profileWeightKg;

  bool get reminderEnabled => _reminderEnabled;
  int get startMinutes => _startMinutes;
  int get endMinutes => _endMinutes;
  int get intervalMinutes => _intervalMinutes;
  bool get activeReminderPrompt => _activeReminderPrompt;

  int get totalMlToday => _entries.fold(0, (sum, e) => sum + e.amountMl);
  double get progressPercent =>
      _dailyGoalMl > 0 ? (totalMlToday / _dailyGoalMl).clamp(0.0, 1.0) : 0.0;

  int get recommendedGoalFromWeight {
    if (_profileWeightKg == null || _profileWeightKg! <= 0) return 2000;
    final raw = HealthCalculator.getRecommendedWater(_profileWeightKg!).round();
    return ((raw / 50).round() * 50).clamp(1200, 4000);
  }

  List<DateTime> get todayScheduleSlots {
    if (_intervalMinutes <= 0 || _endMinutes <= _startMinutes) return [];
    final now = DateTime.now();
    final baseDay = DateTime(now.year, now.month, now.day);
    final List<DateTime> slots = [];
    for (int m = _startMinutes; m <= _endMinutes; m += _intervalMinutes) {
      slots.add(baseDay.add(Duration(minutes: m)));
    }
    return slots;
  }

  int get cupMl {
    final slotCount = todayScheduleSlots.length;
    if (slotCount <= 0) return 250;
    final perCup = (_dailyGoalMl / slotCount).round();
    return ((perCup / 50).round() * 50).clamp(150, 500);
  }

  DateTime? get nextReminderTime {
    if (!_reminderEnabled) return null;
    final now = DateTime.now();
    if (_snoozedUntil != null && _snoozedUntil!.isAfter(now)) {
      return _snoozedUntil;
    }
    final slots = todayScheduleSlots;
    for (final slot in slots) {
      if (slot.isAfter(now)) return slot;
    }
    if (slots.isEmpty) return null;
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return tomorrow.add(Duration(minutes: _startMinutes));
  }

  WaterIntakeViewModel({HealthRepository? repository})
      : _repository = repository ?? HealthRepository();

  Future<void> initAndSync({double? weightKg}) async {
    if (weightKg != null && weightKg > 0) {
      _profileWeightKg = weightKg;
    }
    await _loadSettings();
    if (!_isCustomGoal && _profileWeightKg != null && _profileWeightKg! > 0) {
      _dailyGoalMl = recommendedGoalFromWeight;
    }
    _startTicker();
    safeNotifyListeners();
  }

  Future<void> loadEntries(
    String userId, {
    DateTime? date,
    double? profileWeightKg,
  }) async {
    _selectedDate = date ?? DateTime.now();
    if (profileWeightKg != null && profileWeightKg > 0) {
      _profileWeightKg = profileWeightKg;
    }
    await runBusyFuture(() async {
      await _loadSettings();
      if (!_isCustomGoal && _profileWeightKg != null && _profileWeightKg! > 0) {
        _dailyGoalMl = recommendedGoalFromWeight;
      }
      _entries = await _repository.getWaterIntake(userId, _selectedDate);
      _startTicker();
    }, fallbackError: 'Không thể tải lịch sử uống nước');
  }

  Future<void> setDailyGoal(int ml, {bool isCustom = true}) async {
    _dailyGoalMl = ml;
    _isCustomGoal = isCustom;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefGoalMl, ml);
    await prefs.setBool(_prefIsCustomGoal, isCustom);
    safeNotifyListeners();
  }

  Future<void> resetGoalToRecommended() async {
    _isCustomGoal = false;
    _dailyGoalMl = recommendedGoalFromWeight;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefIsCustomGoal, false);
    await prefs.setInt(_prefGoalMl, _dailyGoalMl);
    safeNotifyListeners();
  }

  Future<void> updateReminderSettings({
    bool? enabled,
    int? startMinutes,
    int? endMinutes,
    int? intervalMinutes,
  }) async {
    if (enabled != null) _reminderEnabled = enabled;
    if (startMinutes != null) _startMinutes = startMinutes;
    if (endMinutes != null) _endMinutes = endMinutes;
    if (intervalMinutes != null) _intervalMinutes = intervalMinutes;
    _snoozedUntil = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefReminderEnabled, _reminderEnabled);
    await prefs.setInt(_prefStartMinutes, _startMinutes);
    await prefs.setInt(_prefEndMinutes, _endMinutes);
    await prefs.setInt(_prefIntervalMinutes, _intervalMinutes);

    if (!_reminderEnabled) {
      _activeReminderPrompt = false;
    }
    _startTicker();
    safeNotifyListeners();
  }

  Future<void> addEntry(WaterIntakeModel entry) async {
    await runBusyFuture(() async {
      final added = await _repository.addWaterIntake(entry);
      _entries.add(added);
      _activeReminderPrompt = false;
      _snoozedUntil = null;
    }, fallbackError: 'Không thể thêm lượng nước uống');
  }

  Future<void> deleteEntry(String id) async {
    await runBusyFuture(() async {
      await _repository.deleteWaterIntake(id);
      _entries.removeWhere((e) => e.id == id);
    }, fallbackError: 'Không thể xóa bản ghi nước uống');
  }

  void snoozeReminder({int minutes = 15}) {
    _activeReminderPrompt = false;
    _snoozedUntil = DateTime.now().add(Duration(minutes: minutes));
    safeNotifyListeners();
  }

  void dismissReminderPrompt() {
    _activeReminderPrompt = false;
    safeNotifyListeners();
  }

  Future<void> triggerTestReminder() async {
    _activeReminderPrompt = true;
    safeNotifyListeners();
    try {
      await NotificationService.showImmediateNotification(
        title: '💧 Đến giờ uống nước!',
        body: 'Hãy uống ngay 1 ly ~$cupMl ml để đạt mục tiêu $_dailyGoalMl ml hôm nay nhé.',
      );
    } catch (_) {}
  }

  bool isSlotCompleted(DateTime slot) {
    final halfWindow = Duration(minutes: (_intervalMinutes ~/ 2).clamp(20, 60));
    return _entries.any((e) {
      final diff = e.loggedAt.difference(slot).abs();
      return diff <= halfWindow;
    });
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isCustomGoal = prefs.getBool(_prefIsCustomGoal) ?? false;
      _dailyGoalMl = prefs.getInt(_prefGoalMl) ?? _dailyGoalMl;
      _reminderEnabled = prefs.getBool(_prefReminderEnabled) ?? true;
      _startMinutes = prefs.getInt(_prefStartMinutes) ?? (7 * 60);
      _endMinutes = prefs.getInt(_prefEndMinutes) ?? (21 * 60);
      _intervalMinutes = prefs.getInt(_prefIntervalMinutes) ?? 120;
    } catch (_) {}
  }

  void _startTicker() {
    _reminderTicker?.cancel();
    if (!_reminderEnabled) return;
    _reminderTicker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!_reminderEnabled || totalMlToday >= _dailyGoalMl) return;
      final now = DateTime.now();
      if (_snoozedUntil != null && now.isBefore(_snoozedUntil!)) return;
      for (final slot in todayScheduleSlots) {
        if (slot.hour == now.hour && slot.minute == now.minute && !isSlotCompleted(slot)) {
          _activeReminderPrompt = true;
          safeNotifyListeners();
          break;
        }
      }
    });
  }

  @override
  void dispose() {
    _reminderTicker?.cancel();
    super.dispose();
  }
}
