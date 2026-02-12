import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:nish/database/app_database.dart';
import '../repositories/daily_checkin_repository.dart';
import '../repositories/routine_repository.dart';
import '../../nutrition/repositories/nutrition_repository.dart';
import '../../money/repositories/money_repository.dart';
import '../../../common/repositories/user_repository.dart';
import 'package:nish/common/utils/date_utils.dart';

class TodayController extends ChangeNotifier {
  final DailyCheckinRepository _dailyRepo = DailyCheckinRepository();
  final RoutineRepository _routineRepo = RoutineRepository();
  final NutritionRepository _nutritionRepo = NutritionRepository();
  final MoneyRepository _moneyRepo = MoneyRepository();
  final UserRepository _userRepo = UserRepository();

  // Reactive State
  DailyCheckin? _todayCheckin;
  UserProfile? _userProfile;
  List<RoutineItem> _routineItems = [];
  List<int> _completedRoutineIds = [];
  int _todayWaterMl = 0;
  int _todayFoodCount = 0;
  double _todayExpenseTotal = 0;
  bool _isLoading = true;
  bool _isSaving = false;

  // Stream Subscriptions
  final List<StreamSubscription> _subscriptions = [];

  // Getters
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  DailyCheckin? get checkin => _todayCheckin;
  UserProfile? get userProfile => _userProfile;
  List<RoutineItem> get routineItems => _routineItems;
  List<int> get completedRoutineIds => _completedRoutineIds;
  int get todayWaterMl => _todayWaterMl;
  int get todayFoodCount => _todayFoodCount;
  double get todayExpenseTotal => _todayExpenseTotal;

  /// Daily Score Calculation (0-100)
  int get dailyScore {
    int score = 0;

    // 1. Workout (+30)
    if (_todayCheckin?.workoutDone == true) score += 30;

    // 2. Routine Items (+5 each, max 40)
    int routinePoints = _completedRoutineIds.length * 5;
    if (routinePoints > 40) routinePoints = 40;
    score += routinePoints;

    // 3. Water (max 20) - scale based on waterGoalMl
    final waterGoal = _userProfile?.waterGoalMl ?? 2000.0;
    if (waterGoal > 0) {
      int waterPoints = ((_todayWaterMl / waterGoal) * 20).round();
      score += waterPoints.clamp(0, 20);
    }

    // 4. Food Logging (+10 if logged at least 1 meal)
    if (_todayFoodCount > 0) score += 10;

    return score.clamp(0, 100);
  }

  TodayController() {
    _initStreams();
  }

  void _initStreams() {
    _isLoading = true;
    notifyListeners();

    // 1. Watch Checkin
    _subscriptions.add(
      _dailyRepo.watchTodayCheckin().listen(
        (data) {
          if (data != null) {
            _todayCheckin = data;
            _parseRoutineNotes();
            notifyListeners();
            debugPrint('DEBUG: Daily checkin initialized: ${data.id}');
          }
        },
        onError: (e) {
          debugPrint('ERROR: checkin stream failed: $e');
        },
      ),
    );

    // 2. Watch Water
    _subscriptions.add(
      _nutritionRepo.watchDailyWaterTotal().listen((data) {
        _todayWaterMl = data;
        notifyListeners();
        debugPrint('DEBUG: Water updated: $data');
      }),
    );

    // 3. Watch Food
    _subscriptions.add(
      _nutritionRepo.watchDailyFoodCount().listen((data) {
        _todayFoodCount = data;
        notifyListeners();
        debugPrint('DEBUG: Food count updated: $data');
      }),
    );

    // 4. Watch Expense
    _subscriptions.add(
      _moneyRepo.watchDailyExpenseTotal().listen((data) {
        _todayExpenseTotal = data;
        notifyListeners();
        debugPrint('DEBUG: Expense updated: $data');
      }),
    );

    // 5. Watch User Profile
    _subscriptions.add(
      _userRepo.watchUserProfile().listen((data) {
        _userProfile = data;
        notifyListeners();
      }),
    );
  }

  void _parseRoutineNotes() {
    if (_todayCheckin?.notes != null && _todayCheckin!.notes!.startsWith('[')) {
      try {
        final List<dynamic> parsed = jsonDecode(_todayCheckin!.notes!);
        _completedRoutineIds = parsed.cast<int>();
      } catch (e) {
        _completedRoutineIds = [];
      }
    }
  }

  Future<void> loadData() async {
    // Ensure checkin exists
    try {
      await _dailyRepo.getTodayCheckin();
      _routineItems = await _routineRepo.getRoutineItems();
    } catch (e) {
      debugPrint('Error loading initial data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleWorkout() async {
    try {
      if (_todayCheckin == null) await loadData();
      if (_todayCheckin == null) return;

      if (_isSaving) return;
      _isSaving = true;
      notifyListeners();

      debugPrint(
        'DEBUG: Toggling workout. Current: ${_todayCheckin!.workoutDone}',
      );
      await _dailyRepo.toggleWorkoutDone(
        _todayCheckin!.id,
        _todayCheckin!.workoutDone,
      );
      debugPrint('DEBUG: Workout toggled.');
    } catch (e, stack) {
      debugPrint('ERROR: toggleWorkout failed: $e\n$stack');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> toggleRoutineItem(int id) async {
    try {
      if (_todayCheckin == null) await loadData();
      if (_todayCheckin == null) return;

      final List<int> newIds = List.from(_completedRoutineIds);
      if (newIds.contains(id)) {
        newIds.remove(id);
      } else {
        newIds.add(id);
      }

      // Calculate routine score: (completed / total) * 100
      final total = _routineItems.length;
      final score = total > 0 ? ((newIds.length / total) * 100).round() : 0;

      await _dailyRepo.updateRoutineItems(_todayCheckin!.id, newIds, score);
    } catch (e, stack) {
      debugPrint('ERROR: toggleRoutineItem failed: $e\n$stack');
      rethrow;
    }
  }

  Future<void> addWater(int amount) async {
    try {
      if (_isSaving) return;
      _isSaving = true;
      notifyListeners();

      debugPrint('DEBUG: Adding water: $amount');
      await _nutritionRepo.addWater(amount);
      debugPrint('DEBUG: Water added.');
    } catch (e, stack) {
      debugPrint('ERROR: addWater failed: $e\n$stack');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> addMeal(String name, double calories, double protein) async {
    try {
      if (_isSaving) return;
      _isSaving = true;
      notifyListeners();

      debugPrint('DEBUG: Adding meal: $name');
      await _nutritionRepo.addMeal(
        name: name,
        calories: calories,
        protein: protein,
      );
      debugPrint('DEBUG: Meal added.');
    } catch (e, stack) {
      debugPrint('ERROR: addMeal failed: $e\n$stack');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> addExpense(double amount, String category, String note) async {
    try {
      if (_isSaving) return;
      _isSaving = true;
      notifyListeners();

      debugPrint('DEBUG: Adding expense: $amount');
      await _moneyRepo.addTransaction(
        amount: amount,
        type: 'expense',
        category: category,
        note: note,
      );
      debugPrint('DEBUG: Expense added.');
    } catch (e, stack) {
      debugPrint('ERROR: addExpense failed: $e\n$stack');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> resetToday() async {
    try {
      final today = AppDateUtils.todayStart();
      debugPrint('DEBUG: Resetting today data for $today');

      await _nutritionRepo.clearDailyFood(today);
      await _nutritionRepo.clearDailyWater(today);
      await _moneyRepo.clearDailyExpenses(today);
      await _dailyRepo.resetDailyCheckin(today);

      // Refresh local state if needed, though streams should update automatically.
      // But _completedRoutineIds is local derived from checkin notes.
      // Resetting checkin notes to '[]' will update the stream,
      // which will trigger _parseRoutineNotes, updating _completedRoutineIds.

      debugPrint('DEBUG: Reset complete.');
    } catch (e, stack) {
      debugPrint('ERROR: resetToday failed: $e\n$stack');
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
