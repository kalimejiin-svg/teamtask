// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'design_system/team_task_theme.dart';
import 'screens/app_root.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const TeamTaskApp());
}

class TeamTaskApp extends StatelessWidget {
  const TeamTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: teamTaskThemeMode,
      builder: (context, themeMode, _) => MaterialApp(
        title: 'TeamTask',
        debugShowCheckedModeBanner: false,
        theme: buildTeamTaskTheme(),
        darkTheme: buildTeamTaskTheme(brightness: Brightness.dark),
        themeMode: themeMode,
        home: const AppRoot(),
      ),
    );
  }
}
