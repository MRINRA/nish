import 'dart:async';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import '../../today/controllers/today_controller.dart';
import '../../../common/repositories/user_repository.dart';
import '../../../database/app_database.dart';

class OnboardingController extends ChangeNotifier {
  final UserRepository _userRepo;
  final TodayController _todayController;

  int _currentStep = 0;
  
  // Profile Basics
  String name = '';
  double heightCm = 170.0;
  double startingWeightKg = 70.0;

  // Targets
  double proteinGoalG = 150.0;
  double waterGoalMl = 2000.0;
  double savingsGoal = 10000.0;

  // Working Test Flags
  bool _isTestWaterDone = false;
  bool _isTestMealDone = false;
  bool _isTestExpenseDone = false;
  bool _isTestWorkoutDone = false;

  int get currentStep => _currentStep;
  bool get isTestWaterDone => _isTestWaterDone;
  bool get isTestMealDone => _isTestMealDone;
  bool get isTestExpenseDone => _isTestExpenseDone;
  bool get isTestWorkoutDone => _isTestWorkoutDone;

  final List<StreamSubscription> _subscriptions = [];

  OnboardingController(this._userRepo, this._todayController) {
    _todayController.addListener(_onTodayChanged);
  }

  void _onTodayChanged() {
    bool changed = false;
    if (!_isTestWaterDone && _todayController.todayWaterMl > 0) {
      _isTestWaterDone = true;
      changed = true;
    }
    if (!_isTestMealDone && _todayController.todayFoodCount > 0) {
      _isTestMealDone = true;
      changed = true;
    }
    if (!_isTestExpenseDone && _todayController.todayExpenseTotal > 0) {
      _isTestExpenseDone = true;
      changed = true;
    }
    if (!_isTestWorkoutDone && _todayController.checkin?.workoutDone == true) {
      _isTestWorkoutDone = true;
      changed = true;
    }
    if (changed) notifyListeners();
  }
  
  void checkInitialState() {
    _onTodayChanged();
  }

  void nextStep() {
    _currentStep++;
    notifyListeners();
  }

  void prevStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding() async {
    // 1. Save Profile Data
    final companion = UserProfilesCompanion(
      name: Value(name),
      heightCm: Value(heightCm),
      startingWeightKg: Value(startingWeightKg),
      currentWeightKg: Value(startingWeightKg),
      proteinGoalG: Value(proteinGoalG),
      waterGoalMl: Value(waterGoalMl),
      savingsGoal: Value(savingsGoal),
      isSetupComplete: const Value(true),
    );
    
    await _userRepo.updateProfile(companion);
  }

  @override
  void dispose() {
    _todayController.removeListener(_onTodayChanged);
    for (var s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }
}
