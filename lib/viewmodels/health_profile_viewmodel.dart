import '../core/base/base_view_model.dart';
import '../core/utils/mock_data_seeder.dart';
import '../data/repositories/health_repository.dart';
import '../models/health_profile_model.dart';

class HealthProfileViewModel extends BaseViewModel {
  final HealthRepository _repository;

  List<HealthProfileModel> _profiles = [];
  HealthProfileModel? _selectedProfile;

  List<HealthProfileModel> get profiles => List.unmodifiable(_profiles);
  HealthProfileModel? get selectedProfile => _selectedProfile;

  HealthProfileViewModel({HealthRepository? repository})
      : _repository = repository ?? HealthRepository();

  Future<void> loadProfiles(String userId) async {
    await runBusyFuture(() async {
      _profiles = await _repository.getHealthProfiles(userId);
      if (_profiles.isEmpty) {
        _selectedProfile = null;
      } else if (_selectedProfile == null ||
          !_profiles.any((p) => p.id == _selectedProfile!.id)) {
        _selectedProfile = _profiles.firstWhere(
          (p) => p.isDefault,
          orElse: () => _profiles.first,
        );
      }
    }, fallbackError: 'Không thể tải danh sách hồ sơ sức khỏe');
  }

  void selectProfile(HealthProfileModel profile) {
    _selectedProfile = profile;
    safeNotifyListeners();
  }

  Future<void> addProfile(HealthProfileModel profile) async {
    await runBusyFuture(() async {
      final added = await _repository.addHealthProfile(profile);
      _profiles.add(added);
      _selectedProfile ??= added;
    }, fallbackError: 'Không thể thêm hồ sơ sức khỏe');
  }

  Future<void> updateProfile(HealthProfileModel profile) async {
    await runBusyFuture(() async {
      await _repository.updateHealthProfile(profile);
      final idx = _profiles.indexWhere((p) => p.id == profile.id);
      if (idx >= 0) _profiles[idx] = profile;
      if (_selectedProfile?.id == profile.id) _selectedProfile = profile;
    }, fallbackError: 'Không thể cập nhật hồ sơ sức khỏe');
  }

  Future<void> deleteProfile(String profileId) async {
    await runBusyFuture(() async {
      await _repository.deleteHealthProfile(profileId);
      _profiles.removeWhere((p) => p.id == profileId);
      if (_selectedProfile?.id == profileId) {
        _selectedProfile = _profiles.isNotEmpty ? _profiles.first : null;
      }
    }, fallbackError: 'Không thể xóa hồ sơ sức khỏe');
  }

  Future<void> seedTestData(String userId) async {
    await runBusyFuture(() async {
      await MockDataSeeder.seedAllTestData(userId);
      _profiles = await _repository.getHealthProfiles(userId);
      if (_profiles.isNotEmpty) {
        _selectedProfile = _profiles.firstWhere(
          (p) => p.isDefault,
          orElse: () => _profiles.first,
        );
      }
    }, fallbackError: 'Không thể nạp dữ liệu thử nghiệm');
  }
}
