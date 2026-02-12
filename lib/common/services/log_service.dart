import 'dart:collection';
import 'package:flutter/foundation.dart';

class LogEntry {
  final String type;
  final String message;
  final DateTime timestamp;

  LogEntry(this.type, this.message) : timestamp = DateTime.now();
}

class AppLogService extends ChangeNotifier {
  static final AppLogService _instance = AppLogService._internal();
  factory AppLogService() => _instance;
  AppLogService._internal();

  final Queue<LogEntry> _logs = Queue<LogEntry>();
  
  List<LogEntry> get logs => _logs.toList().reversed.toList();

  void log(String type, String message) {
    _logs.add(LogEntry(type, message));
    if (_logs.length > 50) {
      _logs.removeFirst();
    }
    debugPrint('[$type] $message');
    notifyListeners();
  }

  void clear() {
    _logs.clear();
    notifyListeners();
  }
}
