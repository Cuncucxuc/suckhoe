class MealAnalysisResult {
  final String foodName;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final String details;
  final String advice;

  const MealAnalysisResult({
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.details,
    required this.advice,
  });

  factory MealAnalysisResult.fromMap(Map<String, dynamic> map) {
    return MealAnalysisResult(
      foodName: map['foodName'] ?? 'Món ăn tự chọn',
      calories: (map['calories'] ?? 350).toDouble(),
      protein: (map['protein'] ?? 15).toDouble(),
      carbs: (map['carbs'] ?? 45).toDouble(),
      fat: (map['fat'] ?? 10).toDouble(),
      details: map['details'] ?? 'Phần ăn tiêu chuẩn',
      advice: map['advice'] ?? 'Nên cân bằng chất xơ và uống đủ nước sau bữa ăn.',
    );
  }
}
