import 'package:shared_preferences/shared_preferences.dart';
import '../../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherRepository {
  static const _prefAuto = 'weather_auto_location';
  static const _prefCityName = 'weather_city_name';
  static const _prefCityRegion = 'weather_city_region';
  static const _prefLat = 'weather_city_lat';
  static const _prefLon = 'weather_city_lon';

  final WeatherService _service;

  WeatherRepository({WeatherService? service})
      : _service = service ?? WeatherService();

  Future<bool> isAutoLocationEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefAuto) ?? true;
  }

  Future<void> setAutoLocationEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefAuto, enabled);
  }

  Future<WeatherCity?> getSavedCity() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString(_prefCityName);
    final savedLat = prefs.getDouble(_prefLat);
    final savedLon = prefs.getDouble(_prefLon);
    if (savedName != null && savedLat != null && savedLon != null) {
      return WeatherCity(
        name: savedName,
        region: prefs.getString(_prefCityRegion),
        latitude: savedLat,
        longitude: savedLon,
      );
    }
    return null;
  }

  Future<void> saveCity(WeatherCity city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefAuto, false);
    await prefs.setString(_prefCityName, city.name);
    await prefs.setString(_prefCityRegion, city.region ?? '');
    await prefs.setDouble(_prefLat, city.latitude);
    await prefs.setDouble(_prefLon, city.longitude);
  }

  Future<WeatherCity> detectLocationByIp() => _service.detectLocationByIp();

  Future<WeatherData> fetchWeather(
    WeatherCity city, {
    required bool isAutoDetected,
  }) =>
      _service.fetchWeather(city, isAutoDetected: isAutoDetected);

  Future<List<WeatherCity>> searchCities(String query) =>
      _service.searchCities(query);
}
