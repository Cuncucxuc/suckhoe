import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../models/weather_model.dart';

class WeatherService {
  static const Duration _timeout = Duration(seconds: 10);

  Future<WeatherCity?> _detectLocationByGps() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (_) {
        pos = await Geolocator.getLastKnownPosition();
      }

      if (pos == null) return null;

      final resolved = await _reverseGeocode(pos.latitude, pos.longitude);
      return WeatherCity(
        name: resolved.name,
        region: resolved.region,
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
    } catch (e) {
      debugPrint('GPS detect failed: $e');
      return null;
    }
  }

  Future<({String name, String? region})> _reverseGeocode(
    double lat,
    double lon,
  ) async {
    try {
      final uri = Uri.https(
        'api.bigdatacloud.net',
        '/data/reverse-geocode-client',
        {
          'latitude': lat.toStringAsFixed(5),
          'longitude': lon.toStringAsFixed(5),
          'localityLanguage': 'vi',
        },
      );
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final locality = (data['locality'] as String?)?.trim() ?? '';
        final city = (data['city'] as String?)?.trim() ?? '';
        final admin = (data['principalSubdivision'] as String?)?.trim() ?? '';
        final country = (data['countryName'] as String?)?.trim();

        final primary = city.isNotEmpty
            ? _normalizeCityName(city)
            : (admin.isNotEmpty
                ? _normalizeCityName(admin)
                : (locality.isNotEmpty ? locality : 'Vị trí hiện tại'));
        final displayName = (locality.isNotEmpty &&
                locality.toLowerCase() != primary.toLowerCase() &&
                !primary.toLowerCase().contains(locality.toLowerCase()))
            ? '$locality, $primary'
            : primary;
        return (name: displayName, region: country);
      }
    } catch (e) {
      debugPrint('BigDataCloud reverse geocode failed: $e');
    }

    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'lat': lat.toStringAsFixed(5),
        'lon': lon.toStringAsFixed(5),
        'format': 'json',
        'accept-language': 'vi',
      });
      final res = await http
          .get(uri, headers: const {'User-Agent': 'SucKhoePlusApp/1.0'})
          .timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final addr = data['address'] as Map<String, dynamic>?;
        if (addr != null) {
          final district = (addr['suburb'] ??
                  addr['city_district'] ??
                  addr['county'] ??
                  addr['town'] ??
                  '')
              .toString()
              .trim();
          final city = (addr['city'] ?? addr['state'] ?? '').toString().trim();
          final country = addr['country']?.toString().trim();
          if (city.isNotEmpty) {
            final normCity = _normalizeCityName(city);
            final displayName = (district.isNotEmpty &&
                    district.toLowerCase() != normCity.toLowerCase())
                ? '$district, $normCity'
                : normCity;
            return (name: displayName, region: country);
          }
        }
      }
    } catch (e) {
      debugPrint('Nominatim reverse geocode failed: $e');
    }

    return (name: 'Vị trí hiện tại', region: null);
  }

  Future<WeatherCity> detectLocationByIp() async {
    final gpsCity = await _detectLocationByGps();
    if (gpsCity != null) {
      return gpsCity;
    }

    try {
      final res = await http
          .get(Uri.parse('https://get.geojs.io/v1/ip/geo.json'))
          .timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final lat = double.tryParse('${data['latitude']}');
        final lon = double.tryParse('${data['longitude']}');
        final city = (data['city'] as String?)?.trim();
        final region = (data['region'] as String?)?.trim();
        if (lat != null && lon != null) {
          return WeatherCity(
            name: (city != null && city.isNotEmpty)
                ? _normalizeCityName(city)
                : (region != null && region.isNotEmpty ? region : 'Vị trí hiện tại'),
            region: data['country'] as String?,
            latitude: lat,
            longitude: lon,
          );
        }
      }
    } catch (e) {
      debugPrint('GeoJS IP detect failed: $e');
    }

    try {
      final res = await http
          .get(Uri.parse('https://ipwho.is/'))
          .timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        if (data['success'] == true) {
          final lat = (data['latitude'] as num?)?.toDouble();
          final lon = (data['longitude'] as num?)?.toDouble();
          final city = (data['city'] as String?)?.trim();
          if (lat != null && lon != null) {
            return WeatherCity(
              name: (city != null && city.isNotEmpty)
                  ? _normalizeCityName(city)
                  : 'Vị trí hiện tại',
              region: data['country'] as String?,
              latitude: lat,
              longitude: lon,
            );
          }
        }
      }
    } catch (e) {
      debugPrint('ipwho.is IP detect failed: $e');
    }

    return WeatherCity.defaultCity;
  }

  Future<WeatherData> fetchWeather(
    WeatherCity city, {
    bool isAutoDetected = true,
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': city.latitude.toStringAsFixed(4),
      'longitude': city.longitude.toStringAsFixed(4),
      'current':
          'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m',
      'daily': 'temperature_2m_max,temperature_2m_min,uv_index_max',
      'timezone': 'auto',
      'forecast_days': '1',
    });

    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('Không thể tải dữ liệu thời tiết (HTTP ${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    final temp = (current['temperature_2m'] as num).toDouble();
    final apparent = (current['apparent_temperature'] as num?)?.toDouble() ?? temp;
    final humidity = (current['relative_humidity_2m'] as num?)?.round() ?? 0;
    final wind = (current['wind_speed_10m'] as num?)?.toDouble() ?? 0;
    final weatherCode = (current['weather_code'] as num?)?.toInt() ?? 0;
    final isDay = ((current['is_day'] as num?)?.toInt() ?? 1) == 1;

    final maxList = daily['temperature_2m_max'] as List<dynamic>?;
    final minList = daily['temperature_2m_min'] as List<dynamic>?;
    final uvList = daily['uv_index_max'] as List<dynamic>?;

    final maxTemp = (maxList != null && maxList.isNotEmpty)
        ? (maxList.first as num).toDouble()
        : temp;
    final minTemp = (minList != null && minList.isNotEmpty)
        ? (minList.first as num).toDouble()
        : temp;
    final uvMax = (uvList != null && uvList.isNotEmpty && uvList.first != null)
        ? (uvList.first as num).toDouble()
        : 0.0;

    return WeatherData(
      cityName: city.name,
      temperature: temp,
      apparentTemperature: apparent,
      minTemp: minTemp,
      maxTemp: maxTemp,
      humidity: humidity,
      windSpeed: wind,
      uvIndexMax: uvMax,
      weatherCode: weatherCode,
      isDay: isDay,
      updatedAt: DateTime.now(),
      isAutoDetected: isAutoDetected,
    );
  }

  Future<List<WeatherCity>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return [];

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': trimmed,
      'count': '8',
      'language': 'vi',
      'format': 'json',
    });

    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) return [];

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = json['results'] as List<dynamic>?;
    if (results == null) return [];

    return results.map((item) {
      final map = item as Map<String, dynamic>;
      final admin1 = map['admin1'] as String?;
      final country = map['country'] as String?;
      final regionParts = [
        if (admin1 != null && admin1.isNotEmpty) admin1,
        if (country != null && country.isNotEmpty) country,
      ];
      return WeatherCity(
        name: (map['name'] as String?) ?? trimmed,
        region: regionParts.join(', '),
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
      );
    }).toList();
  }

  String _normalizeCityName(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('ho chi minh') || lower.contains('saigon')) {
      return 'TP. Hồ Chí Minh';
    }
    if (lower == 'hanoi' || lower == 'ha noi') {
      return 'Hà Nội';
    }
    if (lower == 'da nang' || lower == 'danang') {
      return 'Đà Nẵng';
    }
    if (lower == 'hai phong' || lower == 'haiphong') {
      return 'Hải Phòng';
    }
    if (lower == 'can tho' || lower == 'cantho') {
      return 'Cần Thơ';
    }
    return raw;
  }
}
