class FoodNutritionItem {
  final String name;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final int defaultGrams;
  final String portionHint;

  const FoodNutritionItem({
    required this.name,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    required this.defaultGrams,
    required this.portionHint,
  });

  double caloriesFor(double grams) => caloriesPer100g * grams / 100.0;
  double proteinFor(double grams) => proteinPer100g * grams / 100.0;
  double carbsFor(double grams) => carbsPer100g * grams / 100.0;
  double fatFor(double grams) => fatPer100g * grams / 100.0;
}

class VietnameseFoods {
  static const List<FoodNutritionItem> items = [
    FoodNutritionItem(
      name: 'Cơm trắng',
      caloriesPer100g: 130,
      proteinPer100g: 2.7,
      carbsPer100g: 28.2,
      fatPer100g: 0.3,
      defaultGrams: 200,
      portionHint: '1 chén ~150-200g',
    ),
    FoodNutritionItem(
      name: 'Cơm gạo lứt',
      caloriesPer100g: 112,
      proteinPer100g: 2.6,
      carbsPer100g: 23.5,
      fatPer100g: 0.9,
      defaultGrams: 200,
      portionHint: '1 chén ~200g',
    ),
    FoodNutritionItem(
      name: 'Cơm sườn nướng',
      caloriesPer100g: 175,
      proteinPer100g: 9.5,
      carbsPer100g: 21.0,
      fatPer100g: 5.8,
      defaultGrams: 350,
      portionHint: '1 đĩa ~350g',
    ),
    FoodNutritionItem(
      name: 'Cơm tấm sườn bì chả',
      caloriesPer100g: 185,
      proteinPer100g: 9.8,
      carbsPer100g: 21.5,
      fatPer100g: 6.5,
      defaultGrams: 380,
      portionHint: '1 đĩa ~380g',
    ),
    FoodNutritionItem(
      name: 'Cơm rang dương châu',
      caloriesPer100g: 182,
      proteinPer100g: 6.4,
      carbsPer100g: 24.5,
      fatPer100g: 6.2,
      defaultGrams: 350,
      portionHint: '1 đĩa ~350g',
    ),
    FoodNutritionItem(
      name: 'Cơm rang dưa bò',
      caloriesPer100g: 178,
      proteinPer100g: 8.5,
      carbsPer100g: 22.0,
      fatPer100g: 6.0,
      defaultGrams: 350,
      portionHint: '1 đĩa ~350g',
    ),
    FoodNutritionItem(
      name: 'Cơm rang trứng',
      caloriesPer100g: 168,
      proteinPer100g: 5.8,
      carbsPer100g: 24.0,
      fatPer100g: 5.2,
      defaultGrams: 300,
      portionHint: '1 đĩa ~300g',
    ),
    FoodNutritionItem(
      name: 'Cơm gà xối mỡ',
      caloriesPer100g: 196,
      proteinPer100g: 10.2,
      carbsPer100g: 22.0,
      fatPer100g: 7.4,
      defaultGrams: 360,
      portionHint: '1 đĩa ~360g',
    ),
    FoodNutritionItem(
      name: 'Cơm gà luộc',
      caloriesPer100g: 155,
      proteinPer100g: 10.5,
      carbsPer100g: 20.5,
      fatPer100g: 3.2,
      defaultGrams: 350,
      portionHint: '1 đĩa ~350g',
    ),
    FoodNutritionItem(
      name: 'Cơm chiên hải sản',
      caloriesPer100g: 172,
      proteinPer100g: 7.8,
      carbsPer100g: 23.0,
      fatPer100g: 5.4,
      defaultGrams: 350,
      portionHint: '1 đĩa ~350g',
    ),
    FoodNutritionItem(
      name: 'Cơm thịt kho trứng',
      caloriesPer100g: 170,
      proteinPer100g: 8.6,
      carbsPer100g: 21.0,
      fatPer100g: 5.6,
      defaultGrams: 350,
      portionHint: '1 suất ~350g',
    ),
    FoodNutritionItem(
      name: 'Cơm cá kho tộ',
      caloriesPer100g: 152,
      proteinPer100g: 9.2,
      carbsPer100g: 20.8,
      fatPer100g: 3.4,
      defaultGrams: 350,
      portionHint: '1 suất ~350g',
    ),
    FoodNutritionItem(
      name: 'Phở bò tái nạm',
      caloriesPer100g: 92,
      proteinPer100g: 5.8,
      carbsPer100g: 12.2,
      fatPer100g: 2.2,
      defaultGrams: 500,
      portionHint: '1 tô ~500g',
    ),
    FoodNutritionItem(
      name: 'Phở gà',
      caloriesPer100g: 84,
      proteinPer100g: 5.6,
      carbsPer100g: 11.8,
      fatPer100g: 1.6,
      defaultGrams: 500,
      portionHint: '1 tô ~500g',
    ),
    FoodNutritionItem(
      name: 'Bún chả Hà Nội',
      caloriesPer100g: 138,
      proteinPer100g: 7.2,
      carbsPer100g: 16.5,
      fatPer100g: 4.8,
      defaultGrams: 400,
      portionHint: '1 suất ~400g',
    ),
    FoodNutritionItem(
      name: 'Bún bò Huế',
      caloriesPer100g: 98,
      proteinPer100g: 6.2,
      carbsPer100g: 12.0,
      fatPer100g: 2.8,
      defaultGrams: 500,
      portionHint: '1 tô ~500g',
    ),
    FoodNutritionItem(
      name: 'Bún riêu cua',
      caloriesPer100g: 88,
      proteinPer100g: 5.4,
      carbsPer100g: 11.5,
      fatPer100g: 2.1,
      defaultGrams: 480,
      portionHint: '1 tô ~480g',
    ),
    FoodNutritionItem(
      name: 'Bún thịt nướng',
      caloriesPer100g: 135,
      proteinPer100g: 7.0,
      carbsPer100g: 17.2,
      fatPer100g: 4.2,
      defaultGrams: 380,
      portionHint: '1 tô ~380g',
    ),
    FoodNutritionItem(
      name: 'Bún đậu mắm tôm',
      caloriesPer100g: 162,
      proteinPer100g: 7.8,
      carbsPer100g: 17.5,
      fatPer100g: 6.8,
      defaultGrams: 400,
      portionHint: '1 mẹt ~400g',
    ),
    FoodNutritionItem(
      name: 'Hủ tiếu Nam Vang',
      caloriesPer100g: 94,
      proteinPer100g: 5.5,
      carbsPer100g: 12.8,
      fatPer100g: 2.2,
      defaultGrams: 480,
      portionHint: '1 tô ~480g',
    ),
    FoodNutritionItem(
      name: 'Mì Quảng',
      caloriesPer100g: 126,
      proteinPer100g: 6.8,
      carbsPer100g: 16.0,
      fatPer100g: 3.8,
      defaultGrams: 400,
      portionHint: '1 tô ~400g',
    ),
    FoodNutritionItem(
      name: 'Mì Ý sốt bò bằm',
      caloriesPer100g: 152,
      proteinPer100g: 7.4,
      carbsPer100g: 19.5,
      fatPer100g: 4.8,
      defaultGrams: 350,
      portionHint: '1 đĩa ~350g',
    ),
    FoodNutritionItem(
      name: 'Mì tôm trứng',
      caloriesPer100g: 135,
      proteinPer100g: 4.5,
      carbsPer100g: 17.5,
      fatPer100g: 5.2,
      defaultGrams: 350,
      portionHint: '1 tô ~350g',
    ),
    FoodNutritionItem(
      name: 'Cháo thịt bằm',
      caloriesPer100g: 72,
      proteinPer100g: 4.2,
      carbsPer100g: 10.5,
      fatPer100g: 1.5,
      defaultGrams: 400,
      portionHint: '1 tô ~400g',
    ),
    FoodNutritionItem(
      name: 'Cháo gà',
      caloriesPer100g: 68,
      proteinPer100g: 4.6,
      carbsPer100g: 9.8,
      fatPer100g: 1.2,
      defaultGrams: 400,
      portionHint: '1 tô ~400g',
    ),
    FoodNutritionItem(
      name: 'Cháo yến mạch',
      caloriesPer100g: 71,
      proteinPer100g: 2.5,
      carbsPer100g: 12.0,
      fatPer100g: 1.5,
      defaultGrams: 300,
      portionHint: '1 tô ~300g',
    ),
    FoodNutritionItem(
      name: 'Bánh mì thịt chả',
      caloriesPer100g: 235,
      proteinPer100g: 10.2,
      carbsPer100g: 29.5,
      fatPer100g: 8.4,
      defaultGrams: 200,
      portionHint: '1 ổ ~200g',
    ),
    FoodNutritionItem(
      name: 'Bánh mì ốp la',
      caloriesPer100g: 220,
      proteinPer100g: 9.6,
      carbsPer100g: 27.0,
      fatPer100g: 8.0,
      defaultGrams: 180,
      portionHint: '1 ổ ~180g',
    ),
    FoodNutritionItem(
      name: 'Bánh cuốn nhân thịt',
      caloriesPer100g: 142,
      proteinPer100g: 5.6,
      carbsPer100g: 22.0,
      fatPer100g: 3.5,
      defaultGrams: 250,
      portionHint: '1 đĩa ~250g',
    ),
    FoodNutritionItem(
      name: 'Bánh bao nhân thịt',
      caloriesPer100g: 225,
      proteinPer100g: 8.5,
      carbsPer100g: 33.0,
      fatPer100g: 6.4,
      defaultGrams: 150,
      portionHint: '1 cái ~150g',
    ),
    FoodNutritionItem(
      name: 'Xôi xéo',
      caloriesPer100g: 215,
      proteinPer100g: 5.5,
      carbsPer100g: 38.0,
      fatPer100g: 4.5,
      defaultGrams: 200,
      portionHint: '1 gói ~200g',
    ),
    FoodNutritionItem(
      name: 'Xôi gà',
      caloriesPer100g: 210,
      proteinPer100g: 9.2,
      carbsPer100g: 31.5,
      fatPer100g: 5.2,
      defaultGrams: 250,
      portionHint: '1 hộp ~250g',
    ),
    FoodNutritionItem(
      name: 'Xôi mặn',
      caloriesPer100g: 225,
      proteinPer100g: 8.0,
      carbsPer100g: 33.0,
      fatPer100g: 6.8,
      defaultGrams: 250,
      portionHint: '1 hộp ~250g',
    ),
    FoodNutritionItem(
      name: 'Ức gà luộc / áp chảo',
      caloriesPer100g: 165,
      proteinPer100g: 31.0,
      carbsPer100g: 0.0,
      fatPer100g: 3.6,
      defaultGrams: 150,
      portionHint: '1 phần ~150g',
    ),
    FoodNutritionItem(
      name: 'Thịt heo luộc',
      caloriesPer100g: 242,
      proteinPer100g: 25.0,
      carbsPer100g: 0.0,
      fatPer100g: 15.0,
      defaultGrams: 100,
      portionHint: '1 phần ~100g',
    ),
    FoodNutritionItem(
      name: 'Thịt bò xào',
      caloriesPer100g: 195,
      proteinPer100g: 22.0,
      carbsPer100g: 3.5,
      fatPer100g: 10.2,
      defaultGrams: 150,
      portionHint: '1 đĩa nhỏ ~150g',
    ),
    FoodNutritionItem(
      name: 'Cá hồi áp chảo',
      caloriesPer100g: 208,
      proteinPer100g: 20.4,
      carbsPer100g: 0.0,
      fatPer100g: 13.4,
      defaultGrams: 150,
      portionHint: '1 phi lê ~150g',
    ),
    FoodNutritionItem(
      name: 'Trứng gà luộc',
      caloriesPer100g: 155,
      proteinPer100g: 12.6,
      carbsPer100g: 1.1,
      fatPer100g: 10.6,
      defaultGrams: 100,
      portionHint: '2 quả ~100g',
    ),
    FoodNutritionItem(
      name: 'Trứng chiên',
      caloriesPer100g: 196,
      proteinPer100g: 13.6,
      carbsPer100g: 1.0,
      fatPer100g: 15.0,
      defaultGrams: 100,
      portionHint: '2 quả ~100g',
    ),
    FoodNutritionItem(
      name: 'Đậu phụ luộc / rán',
      caloriesPer100g: 120,
      proteinPer100g: 10.0,
      carbsPer100g: 2.5,
      fatPer100g: 7.5,
      defaultGrams: 150,
      portionHint: '2 bìa ~150g',
    ),
    FoodNutritionItem(
      name: 'Salad ức gà',
      caloriesPer100g: 112,
      proteinPer100g: 12.5,
      carbsPer100g: 6.2,
      fatPer100g: 4.0,
      defaultGrams: 280,
      portionHint: '1 tô ~280g',
    ),
    FoodNutritionItem(
      name: 'Rau muống xào tỏi',
      caloriesPer100g: 68,
      proteinPer100g: 2.6,
      carbsPer100g: 5.0,
      fatPer100g: 4.2,
      defaultGrams: 150,
      portionHint: '1 đĩa ~150g',
    ),
    FoodNutritionItem(
      name: 'Rau củ luộc thập cẩm',
      caloriesPer100g: 38,
      proteinPer100g: 2.0,
      carbsPer100g: 7.2,
      fatPer100g: 0.3,
      defaultGrams: 200,
      portionHint: '1 đĩa ~200g',
    ),
    FoodNutritionItem(
      name: 'Canh chua cá lóc',
      caloriesPer100g: 55,
      proteinPer100g: 5.5,
      carbsPer100g: 4.5,
      fatPer100g: 1.6,
      defaultGrams: 300,
      portionHint: '1 bát ~300g',
    ),
    FoodNutritionItem(
      name: 'Khoai lang luộc',
      caloriesPer100g: 86,
      proteinPer100g: 1.6,
      carbsPer100g: 20.1,
      fatPer100g: 0.1,
      defaultGrams: 200,
      portionHint: '1 củ vừa ~200g',
    ),
    FoodNutritionItem(
      name: 'Chuối chín',
      caloriesPer100g: 89,
      proteinPer100g: 1.1,
      carbsPer100g: 22.8,
      fatPer100g: 0.3,
      defaultGrams: 120,
      portionHint: '1 quả ~120g',
    ),
    FoodNutritionItem(
      name: 'Táo tươi',
      caloriesPer100g: 52,
      proteinPer100g: 0.3,
      carbsPer100g: 13.8,
      fatPer100g: 0.2,
      defaultGrams: 180,
      portionHint: '1 quả ~180g',
    ),
    FoodNutritionItem(
      name: 'Sữa tươi không đường',
      caloriesPer100g: 60,
      proteinPer100g: 3.2,
      carbsPer100g: 4.8,
      fatPer100g: 3.2,
      defaultGrams: 220,
      portionHint: '1 hộp ~220g',
    ),
    FoodNutritionItem(
      name: 'Sữa chua không đường',
      caloriesPer100g: 63,
      proteinPer100g: 3.5,
      carbsPer100g: 4.7,
      fatPer100g: 3.3,
      defaultGrams: 100,
      portionHint: '1 hộp ~100g',
    ),
    FoodNutritionItem(
      name: 'Trà sữa trân châu',
      caloriesPer100g: 86,
      proteinPer100g: 1.2,
      carbsPer100g: 15.0,
      fatPer100g: 2.4,
      defaultGrams: 450,
      portionHint: '1 ly ~450g',
    ),
    FoodNutritionItem(
      name: 'Cà phê sữa đá',
      caloriesPer100g: 78,
      proteinPer100g: 1.5,
      carbsPer100g: 12.8,
      fatPer100g: 2.2,
      defaultGrams: 250,
      portionHint: '1 ly ~250g',
    ),
  ];

  static String _normalize(String input) {
    const withDiacritics =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const withoutDiacritics =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    final lower = input.trim().toLowerCase();
    final buffer = StringBuffer();
    for (int i = 0; i < lower.length; i++) {
      final ch = lower[i];
      final idx = withDiacritics.indexOf(ch);
      buffer.write(idx >= 0 ? withoutDiacritics[idx] : ch);
    }
    return buffer.toString();
  }

  static List<FoodNutritionItem> search(String query, {int limit = 8}) {
    final normalizedQuery = _normalize(query);
    if (normalizedQuery.isEmpty) return const [];

    final startsWithMatches = <FoodNutritionItem>[];
    final containsMatches = <FoodNutritionItem>[];

    for (final item in items) {
      final normName = _normalize(item.name);
      if (normName.startsWith(normalizedQuery)) {
        startsWithMatches.add(item);
      } else if (normName.contains(normalizedQuery)) {
        containsMatches.add(item);
      }
    }

    return [...startsWithMatches, ...containsMatches].take(limit).toList();
  }
}
