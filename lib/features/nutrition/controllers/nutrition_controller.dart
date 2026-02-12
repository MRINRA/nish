import 'dart:async';
import 'package:flutter/material.dart';
import '../../nutrition/repositories/nutrition_repository.dart';
import '../../today/repositories/daily_checkin_repository.dart';
import '../../../database/app_database.dart';

class NutritionController extends ChangeNotifier {
  final NutritionRepository _repo = NutritionRepository();

  // Streams
  Stream<int> get dailyWater => _repo.watchDailyWaterTotal();
  Stream<List<WaterEntry>> get dailyWaterEntries =>
      _repo.watchDailyWaterEntries();
  Stream<int> get dailyFoodCount => _repo.watchDailyFoodCount();
  Stream<List<FoodEntry>> get dailyFoodEntries => _repo.watchDailyFoodEntries();
  Stream<List<FoodEntry>> get recentMeals => _repo.watchRecentMeals();
  Stream<List<FoodEntry>> get favoriteMeals => _repo.watchFavorites();

  // Targets (Hardcoded for now, ideal: from UserProfile)
  final int targetWaterMl = 3000;
  final double targetProteinG = 120;
  final double targetCalories = 2200;

  // Aggregated Macros
  double _todayProtein = 0;
  double _todayCarbs = 0;
  double _todayFat = 0;
  double _todayCalories = 0;

  double get todayProtein => _todayProtein;
  double get todayCarbs => _todayCarbs;
  double get todayFat => _todayFat;
  double get todayCalories => _todayCalories;

  Stream<Map<String, double>> get dailyMacros => _repo.watchDailyMacros();
  Stream<List<WaterEntry>> get weeklyWater => _repo.watchWeeklyWaterEntries();
  Stream<List<FoodEntry>> get weeklyFood => _repo.watchWeeklyFoodEntries();
  Stream<List<DailyCheckin>> get weeklyCheckins =>
      _checkinRepo.watchWeeklyCheckins();

  final DailyCheckinRepository _checkinRepo = DailyCheckinRepository();

  final List<StreamSubscription> _subscriptions = [];

  NutritionController() {
    _init();
  }

  void _init() {
    _subscriptions.add(
      _repo.watchDailyMacros().listen((macros) {
        _todayProtein = macros['protein'] ?? 0;
        _todayCarbs = macros['carbs'] ?? 0;
        _todayFat = macros['fat'] ?? 0;
        _todayCalories = macros['calories'] ?? 0;
        notifyListeners();
      }),
    );
  }

  Future<void> addWater(int ml) async {
    try {
      await _repo.addWater(ml);
    } catch (e) {
      debugPrint('Error adding water: $e');
      rethrow;
    }
  }

  Future<void> deleteWater(int id) async {
    try {
      await _repo.deleteWaterEntry(id);
    } catch (e) {
      debugPrint('Error deleting water: $e');
      rethrow;
    }
  }

  Future<void> addMeal({
    required String name,
    double? calories,
    double protein = 0,
    double carbs = 0,
    double fat = 0,
    bool isFavorite = false,
    String? notes,
    String? tags,
  }) async {
    try {
      await _repo.addMeal(
        name: name,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        isFavorite: isFavorite,
        notes: notes,
        tags: tags,
      );
    } catch (e) {
      debugPrint('Error adding meal: $e');
      rethrow;
    }
  }

  Future<void> deleteMeal(int id) async {
    try {
      await _repo.deleteFoodEntry(id);
    } catch (e) {
      debugPrint('Error deleting meal: $e');
      rethrow;
    }
  }

  Future<void> updateMeal(FoodEntry entry) async {
    try {
      await _repo.updateFoodEntry(entry);
    } catch (e) {
      debugPrint('Error updating meal: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    for (var s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }
}
