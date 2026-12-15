import '../core/base/base_view_model.dart';
import '../data/repositories/weather_repository.dart';
import '../models/weather_model.dart';

class WeatherViewModel extends BaseViewModel {
  final WeatherRepository _repository;

  WeatherData? _weather;
  WeatherCity? _currentCity;
  bool _isAutoLocation = true;
  DateTime? _lastFetchedAt;

  WeatherData? get weather => _weather;
  WeatherCity? get currentCity => _currentCity;
  bool get isAutoLocation => _isAutoLocation;
  String? get error => errorMessage;

  WeatherViewModel({WeatherRepository? repository})
      : _repository = repository ?? WeatherRepository();

  Future<void> loadWeather({bool forceRefresh = false}) async {
    if (isLoading) return;
    if (!forceRefresh &&
        _weather != null &&
        _lastFetchedAt != null &&
        DateTime.now().difference(_lastFetchedAt!).inMinutes < 15) {
      return;
    }

    await runBusyFuture(() async {
      _isAutoLocation = await _repository.isAutoLocationEnabled();

      WeatherCity targetCity;
      if (_isAutoLocation) {
        targetCity = await _repository.detectLocationByIp();
      } else {
        targetCity = await _repository.getSavedCity() ?? WeatherCity.defaultCity;
      }

      _currentCity = targetCity;
      _weather = await _repository.fetchWeather(
        targetCity,
        isAutoDetected: _isAutoLocation,
      );
      _lastFetchedAt = DateTime.now();
    }, fallbackError: 'Không thể tải thông tin thời tiết');
  }

  Future<void> selectCity(WeatherCity city) async {
    _isAutoLocation = false;
    _currentCity = city;
    await runBusyFuture(() async {
      await _repository.saveCity(city);
      _weather = await _repository.fetchWeather(city, isAutoDetected: false);
      _lastFetchedAt = DateTime.now();
    }, fallbackError: 'Không thể tải thời tiết cho ${city.name}');
  }

  Future<void> useAutoLocation() async {
    await _repository.setAutoLocationEnabled(true);
    _isAutoLocation = true;
    await loadWeather(forceRefresh: true);
  }

  Future<List<WeatherCity>> searchCities(String query) {
    return _repository.searchCities(query);
  }
}
