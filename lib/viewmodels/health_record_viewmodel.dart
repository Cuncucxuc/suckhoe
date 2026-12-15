import '../core/base/base_view_model.dart';
import '../data/repositories/health_repository.dart';
import '../models/health_record_model.dart';

class HealthRecordViewModel extends BaseViewModel {
  final HealthRepository _repository;

  List<HealthRecordModel> _records = [];

  List<HealthRecordModel> get records => List.unmodifiable(_records);
  HealthRecordModel? get latest => _records.isNotEmpty ? _records.first : null;

  HealthRecordViewModel({HealthRepository? repository})
      : _repository = repository ?? HealthRepository();

  Future<void> loadRecords(String userId, {String? profileId}) async {
    await runBusyFuture(() async {
      _records = await _repository.getHealthRecords(userId, profileId: profileId);
    }, fallbackError: 'Không thể tải lịch sử chỉ số sức khỏe');
  }

  Future<void> addRecord(HealthRecordModel record) async {
    await runBusyFuture(() async {
      final added = await _repository.addHealthRecord(record);
      _records.insert(0, added);
    }, fallbackError: 'Không thể lưu chỉ số sức khỏe');
  }

  Future<void> deleteRecord(String recordId) async {
    await runBusyFuture(() async {
      await _repository.deleteHealthRecord(recordId);
      _records.removeWhere((r) => r.id == recordId);
    }, fallbackError: 'Không thể xóa bản ghi chỉ số');
  }
}
