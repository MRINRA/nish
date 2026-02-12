import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nish/features/routine/controllers/routine_controller.dart';
import 'widgets/routine_guide_view.dart';
import 'widgets/routine_editor.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RoutineController(),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Routine Plan'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Guide'),
                Tab(text: 'Editor'),
              ],
            ),
          ),
          body: const TabBarView(
            children: [
              RoutineGuideView(),
              RoutineEditor(),
            ],
          ),
        ),
      ),
    );
  }
}
