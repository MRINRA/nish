import 'package:flutter/material.dart';
import '../features/today/today_screen.dart';
import '../features/nutrition/nutrition_screen.dart';
import '../features/money/money_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/settings_screen.dart';
import '../database/app_database.dart';
import 'package:provider/provider.dart';
import '../common/theme/nish_tokens.dart';

/// App shell with bottom navigation and tab scaffold.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const List<_TabInfo> _tabs = [
    _TabInfo(label: 'Today', icon: Icons.today_outlined, activeIcon: Icons.today),
    _TabInfo(label: 'Nutrition', icon: Icons.restaurant_outlined, activeIcon: Icons.restaurant),
    // _TabInfo(label: 'Workout', icon: Icons.fitness_center_outlined, activeIcon: Icons.fitness_center),
    _TabInfo(label: 'Money', icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet),
  ];

  @override
  Widget build(BuildContext context) {
    final userProfile = Provider.of<UserProfile?>(context);

    if (userProfile == null || !userProfile.isSetupComplete) {
      return const OnboardingScreen();
    }

    // We use IndexedStack to keep the state of each tab alive.
    return Scaffold(
      backgroundColor: NishTokens.background,
      appBar: _currentIndex == 2 ? null : AppBar(
        title: Text(_tabs[_currentIndex].label),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          TodayScreen(),
          NutritionScreen(),
          MoneyScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: NishTokens.primary.withAlpha(51),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(color: NishTokens.primary, fontWeight: FontWeight.bold);
            }
            return const TextStyle(color: NishTokens.textSecondary);
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: NishTokens.primary);
            }
            return const IconThemeData(color: NishTokens.textSecondary);
          }),
        ),
        child: NavigationBar(
          backgroundColor: NishTokens.surface,
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          destinations: _tabs
              .map((tab) => NavigationDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.activeIcon),
                    label: tab.label,
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _TabInfo {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _TabInfo({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
