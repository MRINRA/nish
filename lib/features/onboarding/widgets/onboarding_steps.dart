import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/onboarding_controller.dart';
import '../../today/controllers/today_controller.dart';
import '../../../common/theme/nish_tokens.dart';

// ── STEP 1: WELCOME ──
class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.auto_awesome, size: 80, color: NishTokens.primary),
          const SizedBox(height: 32),
          Text(
            'Welcome to Nish',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: NishTokens.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Premium companion for your nutrition, workout, and money management.',
            textAlign: TextAlign.center,
            style: TextStyle(color: NishTokens.textSecondary),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: NishTokens.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: NishTokens.primary.withAlpha(51)),
            ),
            child: const Row(
              children: [
                Icon(Icons.security, color: Colors.green),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Offline-first. No login. Your data stays on your device.',
                    style: TextStyle(
                      color: NishTokens.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── STEP 2: PROFILE BASICS ──
class ProfileStep extends StatelessWidget {
  const ProfileStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<OnboardingController>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile Basics', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text(
            'Help us personalize your experience.',
            style: TextStyle(color: NishTokens.textSecondary),
          ),
          const SizedBox(height: 32),

          TextField(
            onChanged: (v) => controller.name = v,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'Enter your name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            style: const TextStyle(color: NishTokens.textPrimary),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) =>
                      controller.heightCm = double.tryParse(v) ?? 170.0,
                  decoration: const InputDecoration(
                    labelText: 'Height (cm)',
                    hintText: '170',
                    prefixIcon: Icon(Icons.height),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: NishTokens.textPrimary),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  onChanged: (v) =>
                      controller.startingWeightKg = double.tryParse(v) ?? 70.0,
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    hintText: '70',
                    prefixIcon: Icon(Icons.monitor_weight_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: NishTokens.textPrimary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── STEP 3: TARGETS ──
class TargetsStep extends StatefulWidget {
  const TargetsStep({super.key});

  @override
  State<TargetsStep> createState() => _TargetsStepState();
}

class _TargetsStepState extends State<TargetsStep> {
  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<OnboardingController>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set Your Targets',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 32),

          _GoalSlider(
            label: 'Daily Protein Goal',
            value: controller.proteinGoalG,
            min: 50,
            max: 300,
            unit: 'g',
            onChanged: (v) => setState(() => controller.proteinGoalG = v),
          ),

          const SizedBox(height: 32),
          _GoalSlider(
            label: 'Daily Water Goal',
            value: controller.waterGoalMl,
            min: 1000,
            max: 5000,
            unit: 'ml',
            onChanged: (v) => setState(() => controller.waterGoalMl = v),
          ),

          const SizedBox(height: 32),
          Text(
            'Monthly Savings Goal (Optional)',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) =>
                controller.savingsGoal = double.tryParse(v) ?? 10000.0,
            decoration: const InputDecoration(
              prefixText: '৳ ',
              hintText: '10000',
            ),
            keyboardType: TextInputType.number,
            style: const TextStyle(color: NishTokens.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _GoalSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final String unit;
  final ValueChanged<double> onChanged;

  const _GoalSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: NishTokens.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${value.toInt()} $unit',
              style: const TextStyle(
                color: NishTokens.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          activeColor: NishTokens.primary,
          inactiveColor: NishTokens.primary.withAlpha(51),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// ── STEP 4: PERMISSIONS ──
class PermissionStep extends StatelessWidget {
  const PermissionStep({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.notifications_active_outlined,
            size: 80,
            color: Colors.orange,
          ),
          const SizedBox(height: 32),
          Text('Stay on track', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          const Text(
            'We can send you reminders for water and daily check-ins to help you reach your goals.',
            textAlign: TextAlign.center,
            style: TextStyle(color: NishTokens.textSecondary),
          ),
          const SizedBox(height: 40),
          ElevatedButton.icon(
            onPressed: () {
              // Trigger permission request logic placeholder
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notification permission requested.'),
                ),
              );
            },
            icon: const Icon(Icons.check),
            label: const Text('Enable Reminders'),
          ),
        ],
      ),
    );
  }
}

// ── STEP 5: WORKING TEST ──
class WorkingTestStep extends StatelessWidget {
  const WorkingTestStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<OnboardingController>(context);
    final todayCtrl = Provider.of<TodayController>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Working Verification',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Test that data is persisting and the UI is updating reactively.',
            style: TextStyle(color: NishTokens.textSecondary),
          ),
          const SizedBox(height: 32),

          _TestItem(
            label: 'Add Water +250ml',
            isDone: controller.isTestWaterDone,
            onTap: () => todayCtrl.addWater(250),
          ),
          _TestItem(
            label: 'Add Quick Meal (Eggs)',
            isDone: controller.isTestMealDone,
            onTap: () => todayCtrl.addMeal('Eggs', 150, 10),
          ),
          _TestItem(
            label: 'Add Expense (50 Test)',
            isDone: controller.isTestExpenseDone,
            onTap: () => todayCtrl.addExpense(50, 'Test', 'Onboarding check'),
          ),
          _TestItem(
            label: 'Toggle Workout Done',
            isDone: controller.isTestWorkoutDone,
            onTap: () => todayCtrl.toggleWorkout(),
          ),

          const SizedBox(height: 24),
          if (!controller.isTestWaterDone ||
              !controller.isTestMealDone ||
              !controller.isTestExpenseDone ||
              !controller.isTestWorkoutDone)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: NishTokens.textMuted,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Complete all 4 checks to proceed.',
                      style: TextStyle(
                        color: NishTokens.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TestItem extends StatelessWidget {
  final String label;
  final bool isDone;
  final VoidCallback onTap;

  const _TestItem({
    required this.label,
    required this.isDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: NishTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDone ? Colors.green.withAlpha(77) : Colors.transparent,
        ),
      ),
      child: ListTile(
        leading: Icon(
          isDone ? Icons.check_circle : Icons.circle_outlined,
          color: isDone ? Colors.green : NishTokens.textSecondary,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isDone ? Colors.green : NishTokens.textPrimary,
            fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        trailing: isDone
            ? const Icon(Icons.verified, color: Colors.blue, size: 20)
            : OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Run'),
              ),
      ),
    );
  }
}

// ── STEP 6: FINISH ──
class FinishStep extends StatelessWidget {
  const FinishStep({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.celebration, size: 100, color: Colors.amber),
          const SizedBox(height: 40),
          Text(
            'Ready to Go!',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            'Your profile and goals are set. Everything is verified and working perfectly.',
            textAlign: TextAlign.center,
            style: TextStyle(color: NishTokens.textSecondary),
          ),
          const SizedBox(height: 32),
          const Text(
            'Tap Finish to start your journey.',
            style: TextStyle(
              color: NishTokens.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
