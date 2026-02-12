import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nish/common/theme/nish_tokens.dart';
import 'controllers/onboarding_controller.dart';
import '../today/controllers/today_controller.dart';
import '../../common/repositories/user_repository.dart';
import 'widgets/onboarding_steps.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userRepo = Provider.of<UserRepository>(context, listen: false);

    // We need TodayController to verify working tests.
    // Usually it's provided in TodayScreen, but here we need it globally or scoped to onboarding.
    return ChangeNotifierProvider(
      create: (_) => TodayController()..loadData(),
      child: Consumer<TodayController>(
        builder: (context, todayCtrl, _) {
          return ChangeNotifierProvider(
            create: (_) => OnboardingController(userRepo, todayCtrl),
            child: const _OnboardingView(),
          );
        },
      ),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final PageController _pageCtrl = PageController();

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<OnboardingController>(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress bar
            LinearProgressIndicator(
              value: (controller.currentStep + 1) / 6,
              backgroundColor: Colors.grey.withAlpha(51),
              valueColor: const AlwaysStoppedAnimation<Color>(
                NishTokens.primary,
              ),
            ),

            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  WelcomeStep(),
                  ProfileStep(),
                  TargetsStep(),
                  PermissionStep(),
                  WorkingTestStep(),
                  FinishStep(),
                ],
              ),
            ),

            // Navigation
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (controller.currentStep > 0 && controller.currentStep < 5)
                    TextButton(
                      onPressed: () {
                        controller.prevStep();
                        _pageCtrl.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text('Back'),
                    )
                  else
                    const SizedBox.shrink(),

                  if (controller.currentStep < 5)
                    ElevatedButton(
                      onPressed: () {
                        // Logic to validate step before proceeding
                        if (_canProceed(controller)) {
                          controller.nextStep();
                          _pageCtrl.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please complete this step first.'),
                            ),
                          );
                        }
                      },
                      child: const Text('Next'),
                    )
                  else
                    ElevatedButton(
                      onPressed: () async {
                        await controller.completeOnboarding();
                        // AppShell watches UserProfile, so it will switch to main app automatically
                      },
                      child: const Text('Finish'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canProceed(OnboardingController controller) {
    if (controller.currentStep == 1) {
      return controller.name.trim().isNotEmpty;
    }
    if (controller.currentStep == 4) {
      // Working test must be all green
      return controller.isTestWaterDone &&
          controller.isTestMealDone &&
          controller.isTestExpenseDone &&
          controller.isTestWorkoutDone;
    }
    return true;
  }
}
