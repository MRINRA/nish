/// Stub localization — English & Bangla string maps.
/// Will be expanded in Phase 2.
class AppStrings {
  AppStrings._();

  static const Map<String, Map<String, String>> _strings = {
    'app_name': {'en': 'Nish', 'bn': 'নিশ'},
    'today': {'en': 'Today', 'bn': 'আজ'},
    'nutrition': {'en': 'Nutrition', 'bn': 'পুষ্টি'},
    'workout': {'en': 'Workout', 'bn': 'ওয়ার্কআউট'},
    'money': {'en': 'Money', 'bn': 'অর্থ'},
    'insights': {'en': 'Insights', 'bn': 'ইনসাইটস'},
    'settings': {'en': 'Settings', 'bn': 'সেটিংস'},
  };

  static String get(String key, {String lang = 'en'}) {
    return _strings[key]?[lang] ?? _strings[key]?['en'] ?? key;
  }
}
