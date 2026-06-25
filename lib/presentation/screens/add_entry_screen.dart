import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/models.dart';
import '../providers/providers.dart';

class AddEntryScreen extends StatefulWidget {
  final VoidCallback? onRecordAdded;

  const AddEntryScreen({super.key, this.onRecordAdded});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Exercise form fields
  ExerciseType _selectedExerciseType = ExerciseType.running;
  final _durationController = TextEditingController();
  double _intensity = 2;
  final _caloriesController = TextEditingController();

  // Diet form fields
  MealType _selectedMealType = MealType.breakfast;
  final _foodNameController = TextEditingController();
  final _portionController = TextEditingController();
  final _caloriesInputController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    _foodNameController.dispose();
    _portionController.dispose();
    _caloriesInputController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.add),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: AppStrings.exerciseRecord),
            Tab(text: AppStrings.dietRecord),
          ],
          labelColor: AppColors.primaryGreen,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primaryGreen,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildExerciseForm(),
          _buildDietForm(),
        ],
      ),
    );
  }

  Widget _buildExerciseForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise Type Selection
          const Text(
            AppStrings.exerciseType,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: ExerciseType.values.map((type) {
              final isSelected = _selectedExerciseType == type;
              return GestureDetector(
                onTap: () => setState(() => _selectedExerciseType = type),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryGreen : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryGreen
                          : AppColors.textHint,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_getExerciseIcon(type),
                          style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(
                        _getExerciseName(type),
                        style: TextStyle(
                          color:
                              isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Duration
          const Text(
            AppStrings.duration,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _durationController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '请输入时长',
              suffixText: AppStrings.durationUnit,
            ),
          ),
          const SizedBox(height: 24),

          // Intensity
          const Text(
            AppStrings.intensity,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Slider(
            value: _intensity,
            min: 0,
            max: 2,
            divisions: 2,
            label: _getIntensityLabel(_intensity.toInt()),
            activeColor: AppColors.primaryGreen,
            onChanged: (value) => setState(() => _intensity = value),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.low, style: TextStyle(color: AppColors.textHint)),
              Text(AppStrings.medium,
                  style: TextStyle(color: AppColors.textHint)),
              Text(AppStrings.high,
                  style: TextStyle(color: AppColors.textHint)),
            ],
          ),
          const SizedBox(height: 24),

          // Calories
          const Text(
            AppStrings.calories,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _caloriesController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: '自动计算或手动输入',
              suffixText: AppStrings.caloriesUnit,
            ),
          ),
          const SizedBox(height: 32),

          // Save Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveExerciseRecord,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text(AppStrings.saveRecord),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDietForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Meal Type Selection
          const Text(
            AppStrings.mealType,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: MealType.values.map((type) {
              final isSelected = _selectedMealType == type;
              return GestureDetector(
                onTap: () => setState(() => _selectedMealType = type),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryGreen : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryGreen
                          : AppColors.textHint,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_getMealIcon(type),
                          style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(
                        _getMealName(type),
                        style: TextStyle(
                          color:
                              isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Food Name
          const Text(
            AppStrings.foodName,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _foodNameController,
            decoration: const InputDecoration(
              hintText: '请输入食物名称',
            ),
          ),
          const SizedBox(height: 24),

          // Portion
          const Text(
            AppStrings.portion,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _portionController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: '请输入分量',
              suffixText: AppStrings.portionUnit,
            ),
          ),
          const SizedBox(height: 24),

          // Nutrients
          const Text(
            '${AppStrings.nutrients} (可选)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _NutrientInput(
                  controller: _caloriesInputController,
                  label: AppStrings.calories,
                  unit: AppStrings.caloriesUnit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NutrientInput(
                  controller: _proteinController,
                  label: AppStrings.protein,
                  unit: 'g',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _NutrientInput(
                  controller: _carbsController,
                  label: AppStrings.carbs,
                  unit: 'g',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NutrientInput(
                  controller: _fatController,
                  label: AppStrings.fat,
                  unit: 'g',
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Save Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveDietRecord,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text(AppStrings.saveRecord),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getExerciseIcon(ExerciseType type) {
    switch (type) {
      case ExerciseType.running:
        return '🏃';
      case ExerciseType.swimming:
        return '🏊';
      case ExerciseType.fitness:
        return '🏋️';
      case ExerciseType.cycling:
        return '🚴';
      case ExerciseType.yoga:
        return '🧘';
      case ExerciseType.other:
        return '⚡';
    }
  }

  String _getExerciseName(ExerciseType type) {
    switch (type) {
      case ExerciseType.running:
        return AppStrings.running;
      case ExerciseType.swimming:
        return AppStrings.swimming;
      case ExerciseType.fitness:
        return AppStrings.fitness;
      case ExerciseType.cycling:
        return AppStrings.cycling;
      case ExerciseType.yoga:
        return AppStrings.yoga;
      case ExerciseType.other:
        return AppStrings.other;
    }
  }

  String _getMealIcon(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return '🌅';
      case MealType.lunch:
        return '☀️';
      case MealType.dinner:
        return '🌙';
      case MealType.snack:
        return '🍪';
    }
  }

  String _getMealName(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return AppStrings.breakfast;
      case MealType.lunch:
        return AppStrings.lunch;
      case MealType.dinner:
        return AppStrings.dinner;
      case MealType.snack:
        return AppStrings.snack;
    }
  }

  String _getIntensityLabel(int value) {
    switch (value) {
      case 0:
        return AppStrings.low;
      case 1:
        return AppStrings.medium;
      case 2:
        return AppStrings.high;
      default:
        return AppStrings.medium;
    }
  }

  void _saveExerciseRecord() async {
    final duration = int.tryParse(_durationController.text) ?? 0;
    final calories = int.tryParse(_caloriesController.text) ?? 0;

    if (duration <= 0) {
      _showSnackBar('请输入有效的运动时长');
      return;
    }

    final record = ExerciseRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: _selectedExerciseType,
      duration: duration,
      intensity: ExerciseIntensity.values[_intensity.toInt()],
      calories: calories,
      timestamp: DateTime.now(),
    );

    final provider = context.read<HealthRecordsProvider>();
    await provider.addExerciseRecord(record);

    // Refresh dashboard
    context.read<DashboardProvider>().refresh();

    _showSnackBar('运动记录已保存');

    // Reset form
    _durationController.clear();
    _caloriesController.clear();
    setState(() {
      _selectedExerciseType = ExerciseType.running;
      _intensity = 2;
    });

    widget.onRecordAdded?.call();
  }

  void _saveDietRecord() async {
    final foodName = _foodNameController.text.trim();
    final portion = int.tryParse(_portionController.text) ?? 0;

    if (foodName.isEmpty) {
      _showSnackBar('请输入食物名称');
      return;
    }

    if (portion <= 0) {
      _showSnackBar('请输入有效的分量');
      return;
    }

    final record = DietRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mealType: _selectedMealType,
      foodName: foodName,
      portion: portion,
      nutrients: Nutrients(
        calories: int.tryParse(_caloriesInputController.text) ?? 0,
        protein: double.tryParse(_proteinController.text) ?? 0,
        carbs: double.tryParse(_carbsController.text) ?? 0,
        fat: double.tryParse(_fatController.text) ?? 0,
      ),
      timestamp: DateTime.now(),
    );

    final provider = context.read<HealthRecordsProvider>();
    await provider.addDietRecord(record);

    // Refresh dashboard
    context.read<DashboardProvider>().refresh();

    _showSnackBar('饮食记录已保存');

    // Reset form
    _foodNameController.clear();
    _portionController.clear();
    _caloriesInputController.clear();
    _proteinController.clear();
    _carbsController.clear();
    _fatController.clear();
    setState(() {
      _selectedMealType = MealType.breakfast;
    });

    widget.onRecordAdded?.call();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _NutrientInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String unit;

  const _NutrientInput({
    required this.controller,
    required this.label,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
      ),
    );
  }
}
