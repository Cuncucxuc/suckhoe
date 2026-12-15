class HealthCalculator {
  static double calculateBMI(double weightKg, double heightCm) {
    if (heightCm <= 0) return 0;
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  static String getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Thiếu cân';
    if (bmi < 23) return 'Bình thường';
    if (bmi < 25) return 'Thừa cân';
    if (bmi < 30) return 'Béo phì độ I';
    return 'Béo phì độ II';
  }

  static String getBMIColor(double bmi) {
    if (bmi < 18.5) return 'info';
    if (bmi < 23) return 'success';
    if (bmi < 25) return 'warning';
    return 'error';
  }

  static String getBloodPressureCategory(int systolic, int diastolic) {
    if (systolic < 120 && diastolic < 80) return 'Bình thường';
    if (systolic < 130 && diastolic < 80) return 'Hơi cao';
    if (systolic < 140 || diastolic < 90) return 'Tăng huyết áp độ I';
    return 'Tăng huyết áp độ II';
  }

  static String getHeartRateCategory(int bpm) {
    if (bpm < 60) return 'Chậm (Bradycardia)';
    if (bpm <= 100) return 'Bình thường';
    return 'Nhanh (Tachycardia)';
  }

  static double getRecommendedWater(double weightKg) => weightKg * 35;

  static double calculateBMR(double weightKg, double heightCm, int age, String gender) {
    if (gender == 'male') {
      return 88.362 + (13.397 * weightKg) + (4.799 * heightCm) - (5.677 * age);
    } else {
      return 447.593 + (9.247 * weightKg) + (3.098 * heightCm) - (4.330 * age);
    }
  }

  static String formatBMI(double bmi) => bmi.toStringAsFixed(1);

  static bool isBloodPressureAlarming(int systolic, int diastolic) {
    return systolic >= 140 || diastolic >= 90 || systolic < 90 || diastolic < 60;
  }
}
