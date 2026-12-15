import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/vietnamese_foods.dart';
import '../../../models/meal_analysis_model.dart';
import '../../../models/meal_model.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/health_profile_viewmodel.dart';
import '../../../viewmodels/meal_viewmodel.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});
  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthViewModel>().user?.uid;
      if (userId != null) context.read<MealViewModel>().loadMeals(userId);
    });
  }

  void _pickAndAnalyzeImage(ImageSource source) async {
    final mealViewModel = context.read<MealViewModel>();
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (file == null) return;

      if (mounted) _showAnalyzingDialog();

      final bytes = await file.readAsBytes();
      final result = await mealViewModel.analyzeMealImage(bytes);

      if (mounted) {
        Navigator.pop(context);
        if (result != null) {
          _showAnalysisResultDialog(result, bytes);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(mealViewModel.errorMessage ?? 'Không thể phân tích món ăn'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        if (mealViewModel.isAnalyzing) Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi chụp/phân tích ảnh: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Phân tích Calo bữa ăn bằng AI', style: AppTextStyles.titleLarge),
              const SizedBox(height: 8),
              Text('Chụp ảnh món ăn để AI tự động tính lượng calo', style: AppTextStyles.bodySmall),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: AppColors.primary, size: 28),
                title: const Text('Chụp ảnh món ăn'),
                subtitle: const Text('Mở máy ảnh chụp trực tiếp đĩa ăn'),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndAnalyzeImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppColors.secondary, size: 28),
                title: const Text('Chọn ảnh từ thư viện'),
                subtitle: const Text('Chọn ảnh chụp món ăn có sẵn'),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndAnalyzeImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAnalyzingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 56,
                height: 56,
                child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
              ),
              const SizedBox(height: 24),
              Text('AI đang nhận diện món ăn...', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              Text(
                'Gemini AI đang tính toán lượng calo, protein, carbs và chất béo của khẩu phần.',
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAnalysisResultDialog(MealAnalysisResult result, Uint8List imageBytes) {
    String selectedMealType = 'lunch';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), shape: BoxShape.circle),
                      child: const Icon(Icons.smart_toy_rounded, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kết quả phân tích từ AI', style: AppTextStyles.titleLarge),
                          Text('Đã nhận diện thành công khẩu phần', style: AppTextStyles.bodySmall.copyWith(color: AppColors.success)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(imageBytes, height: 160, width: double.infinity, fit: BoxFit.cover),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.nutrition.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.nutrition.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(result.foodName, style: AppTextStyles.headlineSmall),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.nutrition, borderRadius: BorderRadius.circular(12)),
                            child: Text('${result.calories.toInt()} kcal', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(result.details, style: AppTextStyles.bodySmall),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _NutrientInfo('Đạm (Protein)', '${result.protein.toStringAsFixed(1)}g', AppColors.primary),
                          _NutrientInfo('Tinh bột (Carbs)', '${result.carbs.toStringAsFixed(1)}g', AppColors.warning),
                          _NutrientInfo('Chất béo (Fat)', '${result.fat.toStringAsFixed(1)}g', AppColors.accent),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.tips_and_updates_rounded, color: AppColors.info, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(result.advice, style: AppTextStyles.bodySmall.copyWith(color: AppColors.onSurface)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('Lưu vào bữa ăn:', style: AppTextStyles.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Bữa sáng'),
                      selected: selectedMealType == 'breakfast',
                      onSelected: (_) => setModalState(() => selectedMealType = 'breakfast'),
                    ),
                    ChoiceChip(
                      label: const Text('Bữa trưa'),
                      selected: selectedMealType == 'lunch',
                      onSelected: (_) => setModalState(() => selectedMealType = 'lunch'),
                    ),
                    ChoiceChip(
                      label: const Text('Bữa tối'),
                      selected: selectedMealType == 'dinner',
                      onSelected: (_) => setModalState(() => selectedMealType = 'dinner'),
                    ),
                    ChoiceChip(
                      label: const Text('Bữa phụ'),
                      selected: selectedMealType == 'snack',
                      onSelected: (_) => setModalState(() => selectedMealType = 'snack'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('Lưu vào nhật ký ăn uống'),
                  onPressed: () async {
                    final userId = context.read<AuthViewModel>().user?.uid;
                    final profileId = context.read<HealthProfileViewModel>().selectedProfile?.id ?? '';
                    if (userId != null) {
                      final meal = MealModel(
                        id: '',
                        profileId: profileId,
                        userId: userId,
                        name: result.foodName,
                        mealType: selectedMealType,
                        calories: result.calories,
                        protein: result.protein,
                        carbs: result.carbs,
                        fat: result.fat,
                        notes: result.details,
                        eatenAt: DateTime.now(),
                        createdAt: DateTime.now(),
                      );
                      await context.read<MealViewModel>().addMeal(meal);
                    }
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                    }
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('✅ Đã lưu món "${result.foodName}" (+${result.calories.toInt()} kcal)'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showManualAddMealDialog(String mealType) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ManualAddMealSheet(mealType: mealType),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meals = context.watch<MealViewModel>();
    final mealTypes = [
      {'type': 'breakfast', 'label': 'Bữa sáng', 'icon': Icons.wb_sunny_rounded, 'color': AppColors.warning},
      {'type': 'lunch', 'label': 'Bữa trưa', 'icon': Icons.restaurant_rounded, 'color': AppColors.nutrition},
      {'type': 'dinner', 'label': 'Bữa tối', 'icon': Icons.nightlight_round, 'color': AppColors.secondary},
      {'type': 'snack', 'label': 'Bữa phụ / Ăn nhẹ', 'icon': Icons.cookie_outlined, 'color': AppColors.accent},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Chế độ dinh dưỡng')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.nutrition.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department_rounded, color: AppColors.nutrition, size: 36),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${meals.totalCaloriesToday.toInt()} kcal', style: AppTextStyles.headlineLarge.copyWith(color: AppColors.nutrition)),
                    Text('Tổng năng lượng nạp vào hôm nay', style: AppTextStyles.bodySmall),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          ...mealTypes.map((mt) {
            final typeMeals = meals.getMealsByType(mt['type'] as String);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(mt['icon'] as IconData, color: mt['color'] as Color),
                    title: Text(mt['label'] as String, style: AppTextStyles.titleMedium),
                    subtitle: Text('${typeMeals.length} món đã ghi nhận', style: AppTextStyles.bodySmall),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Chụp ảnh phân tích AI',
                          icon: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
                          onPressed: _showImageSourcePicker,
                        ),
                        IconButton(
                          tooltip: 'Thêm thủ công',
                          icon: const Icon(Icons.add_circle_rounded, color: AppColors.primary),
                          onPressed: () => _showManualAddMealDialog(mt['type'] as String),
                        ),
                      ],
                    ),
                  ),
                  ...typeMeals.map((m) => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Row(
                      children: [
                        const Icon(Icons.circle, size: 6, color: AppColors.onSurfaceVariant),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.name, style: AppTextStyles.bodyMedium),
                              if (m.notes != null) Text(m.notes!, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
                            ],
                          ),
                        ),
                        if (m.calories != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: AppColors.nutrition.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                            child: Text('${m.calories!.toInt()} kcal', style: TextStyle(color: AppColors.nutrition, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16, color: AppColors.error),
                          onPressed: () => context.read<MealViewModel>().deleteMeal(m.id),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _NutrientInfo extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _NutrientInfo(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.titleMedium.copyWith(color: color, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 10)),
      ],
    );
  }
}

class _ManualAddMealSheet extends StatefulWidget {
  final String mealType;

  const _ManualAddMealSheet({required this.mealType});

  @override
  State<_ManualAddMealSheet> createState() => _ManualAddMealSheetState();
}

class _ManualAddMealSheetState extends State<_ManualAddMealSheet> {
  final _nameCtrl = TextEditingController();
  final _gramsCtrl = TextEditingController();
  final _calCtrl = TextEditingController();

  FoodNutritionItem? _selectedFood;
  List<FoodNutritionItem> _suggestions = [];
  bool _saving = false;

  static const List<int> _quickGrams = [100, 200, 300, 400];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _gramsCtrl.dispose();
    _calCtrl.dispose();
    super.dispose();
  }

  void _onNameChanged(String value) {
    final matches = VietnameseFoods.search(value, limit: 6);
    setState(() {
      _suggestions = matches;
      if (_selectedFood != null &&
          _selectedFood!.name.toLowerCase() != value.trim().toLowerCase()) {
        _selectedFood = null;
      }
    });
  }

  void _selectFood(FoodNutritionItem item) {
    final grams = double.tryParse(_gramsCtrl.text.trim()) ??
        item.defaultGrams.toDouble();
    final safeGrams = grams > 0 ? grams : item.defaultGrams.toDouble();
    setState(() {
      _selectedFood = item;
      _suggestions = [];
      _nameCtrl.text = item.name;
      _gramsCtrl.text = safeGrams.round().toString();
      _calCtrl.text = item.caloriesFor(safeGrams).round().toString();
    });
  }

  void _onGramsChanged(String value) {
    final grams = double.tryParse(value.trim());
    if (_selectedFood != null && grams != null && grams > 0) {
      setState(() {
        _calCtrl.text = _selectedFood!.caloriesFor(grams).round().toString();
      });
    } else {
      setState(() {});
    }
  }

  void _applyQuickGrams(int grams) {
    _gramsCtrl.text = grams.toString();
    _onGramsChanged(grams.toString());
  }

  Future<void> _saveMeal() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    setState(() => _saving = true);
    final userId = context.read<AuthViewModel>().user?.uid;
    final profileId =
        context.read<HealthProfileViewModel>().selectedProfile?.id ?? '';
    final grams = double.tryParse(_gramsCtrl.text.trim());
    final calories = double.tryParse(_calCtrl.text.trim()) ??
        (_selectedFood != null && grams != null && grams > 0
            ? _selectedFood!.caloriesFor(grams)
            : null);

    double? protein;
    double? carbs;
    double? fat;
    if (_selectedFood != null && grams != null && grams > 0) {
      protein = double.parse(_selectedFood!.proteinFor(grams).toStringAsFixed(1));
      carbs = double.parse(_selectedFood!.carbsFor(grams).toStringAsFixed(1));
      fat = double.parse(_selectedFood!.fatFor(grams).toStringAsFixed(1));
    }

    if (userId != null) {
      final meal = MealModel(
        id: '',
        profileId: profileId,
        userId: userId,
        name: grams != null && grams > 0 ? '$name (${grams.round()}g)' : name,
        mealType: widget.mealType,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        notes: grams != null && grams > 0 ? 'Khối lượng: ${grams.round()}g' : null,
        eatenAt: DateTime.now(),
        createdAt: DateTime.now(),
      );
      await context.read<MealViewModel>().addMeal(meal);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final grams = double.tryParse(_gramsCtrl.text.trim()) ?? 0;
    final showMacros = _selectedFood != null && grams > 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text('Ghi nhận món ăn', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nameCtrl,
              onChanged: _onNameChanged,
              decoration: InputDecoration(
                labelText: 'Tên món ăn',
                hintText: 'Gõ VD: cơm, phở, bún, gà...',
                prefixIcon: const Icon(Icons.restaurant_outlined),
                suffixIcon: _nameCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _nameCtrl.clear();
                          setState(() {
                            _selectedFood = null;
                            _suggestions = [];
                          });
                        },
                      )
                    : null,
              ),
            ),
            if (_suggestions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(maxHeight: 210),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: _suggestions.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final item = _suggestions[i];
                    return ListTile(
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      leading: const Icon(
                        Icons.local_dining_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      title: Text(
                        item.name,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${item.caloriesPer100g.round()} kcal / 100g · ${item.portionHint}',
                        style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                      ),
                      trailing: const Icon(
                        Icons.north_west_rounded,
                        size: 16,
                        color: AppColors.onSurfaceVariant,
                      ),
                      onTap: () => _selectFood(item),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _gramsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: _onGramsChanged,
                    decoration: InputDecoration(
                      labelText: 'Khối lượng (g)',
                      hintText: _selectedFood != null
                          ? '${_selectedFood!.defaultGrams}'
                          : 'VD: 300',
                      prefixIcon: const Icon(Icons.scale_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _calCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Calories (kcal)',
                      hintText: 'Tự động tính',
                      prefixIcon: Icon(Icons.local_fire_department_outlined),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (_selectedFood != null)
                  ActionChip(
                    label: Text(
                      'Chuẩn ${_selectedFood!.defaultGrams}g',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    backgroundColor: AppColors.primaryContainer,
                    side: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.35),
                    ),
                    onPressed: () =>
                        _applyQuickGrams(_selectedFood!.defaultGrams),
                  ),
                ..._quickGrams.map((g) {
                  final active = grams.round() == g;
                  return ChoiceChip(
                    label: Text('${g}g', style: const TextStyle(fontSize: 12)),
                    selected: active,
                    onSelected: (_) => _applyQuickGrams(g),
                  );
                }),
              ],
            ),
            if (showMacros) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NutrientInfo(
                      'Calories',
                      '${_selectedFood!.caloriesFor(grams).round()} kcal',
                      AppColors.nutrition,
                    ),
                    _NutrientInfo(
                      'Đạm (P)',
                      '${_selectedFood!.proteinFor(grams).toStringAsFixed(1)}g',
                      AppColors.primary,
                    ),
                    _NutrientInfo(
                      'Tinh bột (C)',
                      '${_selectedFood!.carbsFor(grams).toStringAsFixed(1)}g',
                      AppColors.water,
                    ),
                    _NutrientInfo(
                      'Béo (F)',
                      '${_selectedFood!.fatFor(grams).toStringAsFixed(1)}g',
                      AppColors.accent,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _saveMeal,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Lưu bữa ăn'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
