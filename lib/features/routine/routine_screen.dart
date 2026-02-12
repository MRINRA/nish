import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nish/features/routine/controllers/routine_controller.dart';
import 'widgets/routine_guide_view.dart';
import 'widgets/routine_editor.dart';
import 'widgets/routine_checklist_view.dart';
import '../../../common/theme/nish_tokens.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RoutineController(),
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: NishTokens.background,
          appBar: AppBar(
            backgroundColor: NishTokens.background,
            elevation: 0,
            title: const Text(
              'Routine Plan',
              style: TextStyle(color: NishTokens.textPrimary),
            ),
            iconTheme: const IconThemeData(color: NishTokens.textPrimary),
            bottom: const TabBar(
              labelColor: NishTokens.primary,
              unselectedLabelColor: NishTokens.textSecondary,
              indicatorColor: NishTokens.primary,
              tabs: [
                Tab(text: 'Today', icon: Icon(Icons.check_circle_outline)),
                Tab(text: 'Guide', icon: Icon(Icons.menu_book)),
                Tab(text: 'Editor', icon: Icon(Icons.edit)),
              ],
            ),
          ),
          body: const TabBarView(
            children: [
              RoutineChecklistView(),
              RoutineGuideView(),
              RoutineEditor(),
            ],
          ),
        ),
      ),
    );
  }
}
