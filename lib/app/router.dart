import 'package:flutter/material.dart';
import '../features/today/today_screen.dart';
import '../features/nutrition/nutrition_screen.dart';
import '../features/money/money_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/settings_screen.dart';
import '../database/app_database.dart';
import 'package:provider/provider.dart';
import '../common/theme/nish_tokens.dart';
import '../common/repositories/user_repository.dart';

/// App shell with bottom navigation and tab scaffold.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const List<_TabInfo> _tabs = [
    _TabInfo(
      label: 'Today',
      icon: Icons.today_outlined,
      activeIcon: Icons.today,
    ),
    _TabInfo(
      label: 'Nutrition',
      icon: Icons.restaurant_outlined,
      activeIcon: Icons.restaurant,
    ),
    // _TabInfo(label: 'Workout', icon: Icons.fitness_center_outlined, activeIcon: Icons.fitness_center),
    _TabInfo(
      label: 'Money',
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final userProfile = Provider.of<UserProfile?>(context);

    if (userProfile == null || !userProfile.isSetupComplete) {
      return _OnboardingGate(profile: userProfile);
    }

    // We use IndexedStack to keep the state of each tab alive.
    return Scaffold(
      backgroundColor: NishTokens.background,
      appBar: _currentIndex == 2
          ? null
          : AppBar(
              title: Text(_tabs[_currentIndex].label),
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [TodayScreen(), NutritionScreen(), MoneyScreen()],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: NishTokens.primary.withAlpha(51),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                color: NishTokens.primary,
                fontWeight: FontWeight.bold,
              );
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
              .map(
                (tab) => NavigationDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.activeIcon),
                  label: tab.label,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _OnboardingGate extends StatefulWidget {
  final UserProfile? profile;
  const _OnboardingGate({this.profile});

  @override
  State<_OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<_OnboardingGate> {
  bool _checkingData = true;
  bool _showPrompt = false;

  @override
  void initState() {
    super.initState();
    _checkData();
  }

  Future<void> _checkData() async {
    final repo = context.read<UserRepository>();
    final hasData = await repo.hasExistingLogs();
    if (!mounted) return;

    if (hasData) {
      setState(() {
        _checkingData = false;
        _showPrompt = true;
      });
    } else {
      setState(() => _checkingData = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingData) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_showPrompt) {
      return Scaffold(
        backgroundColor: NishTokens.background,
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: NishTokens.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.storage_rounded,
                  size: 64,
                  color: NishTokens.primary,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Existing data found',
                  style: TextStyle(
                    color: NishTokens.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'We found logs from a previous installation. Would you like to continue with that data or start fresh?',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: NishTokens.textSecondary),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<UserRepository>().markSetupComplete();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NishTokens.primary,
                    ),
                    child: const Text(
                      'Continue with Existing Data',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      await context.read<AppDatabase>().transaction(() async {
                        final db = context.read<AppDatabase>();
                        await db.delete(db.foodEntries).go();
                        await db.delete(db.waterEntries).go();
                        await db.delete(db.moneyTransactions).go();
                        await db.delete(db.dailyCheckins).go();
                        // Keep profile but reset setup flag if needed,
                        // but here the user wants a "Fresh Start".
                      });
                      setState(() => _showPrompt = false);
                    },
                    child: const Text(
                      'Start Fresh (Wipe Data)',
                      style: TextStyle(color: NishTokens.textPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const OnboardingScreen();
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
