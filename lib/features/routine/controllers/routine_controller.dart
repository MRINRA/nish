import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../today/repositories/routine_repository.dart';
import '../../today/repositories/daily_checkin_repository.dart';
import '../../../database/app_database.dart';

class RoutineController extends ChangeNotifier {
  final RoutineRepository _routineRepo = RoutineRepository();
  final DailyCheckinRepository _checkinRepo = DailyCheckinRepository();

  List<RoutineItem> _items = [];
  List<int> _completedIds = [];
  DailyCheckin? _todayCheckin;
  bool _isLoading = true;

  List<RoutineItem> get items => _items;
  List<int> get completedIds => _completedIds;
  bool get isLoading => _isLoading;

  StreamSubscription? _itemsSub;
  StreamSubscription? _checkinSub;

  RoutineController() {
    _init();
  }

  void _init() {
    _loadItems();
    _watchCheckin();
  }

  void _loadItems() {
    _itemsSub = _routineRepo.watchRoutineItems().listen((items) async {
      if (items.isEmpty) {
        try {
           await _routineRepo.getRoutineItems();
        } catch (e) {
          debugPrint('Error importing routine items: $e');
        }
      } else {
        _items = items;
        notifyListeners();
      }
      _isLoading = false;
    });
  }

  void _watchCheckin() {
    _checkinSub = _checkinRepo.watchTodayCheckin().listen((checkin) {
      _todayCheckin = checkin;
      if (checkin != null && checkin.notes != null) {
        try {
          final str = checkin.notes!;
          if (str.startsWith('[')) {
            final List<dynamic> parsed = jsonDecode(str);
            _completedIds = parsed.cast<int>();
          } else {
            _completedIds = [];
          }
        } catch (e) {
          debugPrint('Error parsing routine checkin: $e');
          _completedIds = [];
        }
      } else {
        _completedIds = [];
      }
      notifyListeners();
    });
  }
  
  Future<void> toggleItem(int id) async {
    if (_todayCheckin == null) {
      _todayCheckin = await _checkinRepo.getTodayCheckin();
    }
    
    final newIds = List<int>.from(_completedIds);
    if (newIds.contains(id)) {
      newIds.remove(id);
    } else {
      newIds.add(id);
    }
    
    // Calculate score: (completed / total) * 100
    final total = _items.length;
    final score = total > 0 ? ((newIds.length / total) * 100).round() : 0;
    
    await _checkinRepo.updateRoutineItems(_todayCheckin!.id, newIds, score);
  }

  Future<void> addItem(String title, String? subtitle) async {
    await _routineRepo.addRoutineItem(title, subtitle);
  }

  Future<void> deleteItem(int id) async {
    await _routineRepo.deleteRoutineItem(id);
  }
  
  // Future<void> updateItem(...) - not yet in repo but required for editor
  // I will add it if needed or just skip update for now (User request: "edit items, reorder, add/remove")
  // I should add updateRoutineItem to repo.

  Future<void> updateItem(int id, String title, String? subtitle) async {
    await _routineRepo.updateRoutineItem(id, title, subtitle);
  }

  @override
  void dispose() {
    _itemsSub?.cancel();
    _checkinSub?.cancel();
    super.dispose();
  }
}
