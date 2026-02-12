import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../common/theme/app_theme.dart';
import '../common/services/log_service.dart';
import '../common/repositories/user_repository.dart';
import '../database/app_database.dart';
import 'router.dart';

/// Root widget for the Nish app.
class NishApp extends StatelessWidget {
  const NishApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppLogService()),
        Provider(create: (_) => UserRepository()),
        StreamProvider<UserProfile?>(
          create: (context) =>
              context.read<UserRepository>().watchUserProfile(),
          initialData: null,
        ),
      ],
      child: MaterialApp(
        title: 'Nish',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const AppShell(),
      ),
    );
  }
}
