import 'package:flutter/material.dart';

class WeatherCity {
  final String name;
  final String? region;
  final double latitude;
  final double longitude;

  const WeatherCity({
    required this.name,
    this.region,
    required this.latitude,
    required this.longitude,
  });

  String get displayName =>
      (region != null && region!.isNotEmpty && region != name)
          ? '$name, $region'
          : name;

  static const WeatherCity defaultCity = WeatherCity(
    name: 'TP. Hồ Chí Minh',
    region: 'Việt Nam',
    latitude: 10.8231,
    longitude: 106.6297,
  );

  static const List<WeatherCity> vietnamCities = [
    WeatherCity(name: 'TP. Hồ Chí Minh', region: 'Việt Nam', latitude: 10.8231, longitude: 106.6297),
    WeatherCity(name: 'Hà Nội', region: 'Việt Nam', latitude: 21.0285, longitude: 105.8542),
    WeatherCity(name: 'Đà Nẵng', region: 'Việt Nam', latitude: 16.0544, longitude: 108.2022),
    WeatherCity(name: 'Hải Phòng', region: 'Việt Nam', latitude: 20.8449, longitude: 106.6881),
    WeatherCity(name: 'Cần Thơ', region: 'Việt Nam', latitude: 10.0452, longitude: 105.7469),
    WeatherCity(name: 'Nha Trang', region: 'Khánh Hòa', latitude: 12.2388, longitude: 109.1967),
    WeatherCity(name: 'Đà Lạt', region: 'Lâm Đồng', latitude: 11.9404, longitude: 108.4583),
    WeatherCity(name: 'Huế', region: 'Thừa Thiên Huế', latitude: 16.4637, longitude: 107.5909),
    WeatherCity(name: 'Vũng Tàu', region: 'Bà Rịa - Vũng Tàu', latitude: 10.3460, longitude: 107.0843),
    WeatherCity(name: 'Quy Nhơn', region: 'Bình Định', latitude: 13.7830, longitude: 109.2197),
  ];
}

class WeatherData {
  final String cityName;
  final double temperature;
  final double apparentTemperature;
  final double minTemp;
  final double maxTemp;
  final int humidity;
  final double windSpeed;
  final double uvIndexMax;
  final int weatherCode;
  final bool isDay;
  final DateTime updatedAt;
  final bool isAutoDetected;

  const WeatherData({
    required this.cityName,
    required this.temperature,
    required this.apparentTemperature,
    required this.minTemp,
    required this.maxTemp,
    required this.humidity,
    required this.windSpeed,
    required this.uvIndexMax,
    required this.weatherCode,
    required this.isDay,
    required this.updatedAt,
    this.isAutoDetected = true,
  });

  String get conditionText {
    switch (weatherCode) {
      case 0:
        return isDay ? 'Trời nắng đẹp' : 'Trời quang đãng';
      case 1:
        return 'Ít mây';
      case 2:
        return 'Mây rải rác';
      case 3:
        return 'Nhiều mây';
      case 45:
      case 48:
        return 'Có sương mù';
      case 51:
      case 53:
      case 55:
        return 'Mưa phùn';
      case 56:
      case 57:
        return 'Mưa phùn lạnh';
      case 61:
        return 'Mưa nhẹ';
      case 63:
        return 'Mưa vừa';
      case 65:
        return 'Mưa to';
      case 66:
      case 67:
        return 'Mưa lạnh';
      case 71:
      case 73:
      case 75:
      case 77:
        return 'Có tuyết';
      case 80:
      case 81:
      case 82:
        return 'Mưa rào';
      case 85:
      case 86:
        return 'Mưa tuyết';
      case 95:
        return 'Có giông';
      case 96:
      case 99:
        return 'Giông kèm mưa đá';
      default:
        return 'Ổn định';
    }
  }

  IconData get weatherIcon {
    if (weatherCode == 0) {
      return isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round;
    }
    if (weatherCode == 1 || weatherCode == 2) {
      return isDay ? Icons.wb_cloudy_rounded : Icons.nights_stay_rounded;
    }
    if (weatherCode == 3) {
      return Icons.cloud_rounded;
    }
    if (weatherCode == 45 || weatherCode == 48) {
      return Icons.foggy;
    }
    if ((weatherCode >= 51 && weatherCode <= 67) ||
        (weatherCode >= 80 && weatherCode <= 82)) {
      return Icons.water_drop_rounded;
    }
    if (weatherCode >= 71 && weatherCode <= 86) {
      return Icons.ac_unit_rounded;
    }
    if (weatherCode >= 95) {
      return Icons.thunderstorm_rounded;
    }
    return Icons.wb_sunny_rounded;
  }

  Color get accentColor {
    if (weatherCode >= 95) return const Color(0xFF6366F1);
    if ((weatherCode >= 51 && weatherCode <= 67) ||
        (weatherCode >= 80 && weatherCode <= 82)) {
      return const Color(0xFF0284C7);
    }
    if (!isDay) return const Color(0xFF4F46E5);
    if (temperature >= 33) return const Color(0xFFEA580C);
    if (weatherCode == 0 || weatherCode == 1) return const Color(0xFFF59E0B);
    return const Color(0xFF0D9488);
  }

  bool get isRainy =>
      (weatherCode >= 51 && weatherCode <= 67) ||
      (weatherCode >= 80 && weatherCode <= 82) ||
      weatherCode >= 95;

  String get healthTip {
    if (weatherCode >= 95) {
      return 'Trời có giông, ưu tiên tập luyện trong nhà và hạn chế ra ngoài.';
    }
    if (isRainy) {
      return 'Có mưa, hãy mang theo áo mưa và tập các bài vận động nhẹ trong nhà.';
    }
    if (temperature >= 34) {
      return 'Trời nắng nóng, nhớ uống thêm nước và hạn chế vận động ngoài trời lúc gắt.';
    }
    if (uvIndexMax >= 8 && isDay) {
      return 'Chỉ số UV cao (${uvIndexMax.toStringAsFixed(0)}), nên chống nắng khi ra ngoài.';
    }
    if (temperature <= 18) {
      return 'Trời se lạnh, nhớ giữ ấm cơ thể và khởi động kỹ trước khi tập.';
    }
    return 'Thời tiết dễ chịu, rất thích hợp để đi bộ hoặc chạy bộ ngoài trời!';
  }
}
