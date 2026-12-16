// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:teamtask_client/teamtask_client.dart';

import 'package:teamtask/client.dart';
import 'package:teamtask/design_system/team_task_theme.dart';
import 'package:teamtask/screens/splash_screen.dart';
import 'package:teamtask/screens/settings_screen.dart';
import 'package:teamtask/state/task_insights.dart';
import 'package:teamtask/state/task_sort.dart';
import 'package:teamtask/widgets/task_presentation.dart';
import 'package:teamtask/widgets/task_calendar.dart';

void main() {
  setUp(() {
    teamTaskThemeMode.value = ThemeMode.light;
  });
  tearDown(() {
    teamTaskThemeMode.value = ThemeMode.light;
  });

  testWidgets('splash screen presents the TeamTask brand and loading state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeamTaskTheme(),
        home: const SplashScreen(),
      ),
    );

    expect(find.text('TeamTask'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('task priority pill displays its label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: TaskPill(label: 'High priority', color: TaskColors.red),
          ),
        ),
      ),
    );

    expect(find.text('High priority'), findsOneWidget);
  });

  test('sorting supports both date fields and puts missing due dates last', () {
    final tasks = [
      _task(
        id: 1,
        title: 'No due date',
        dueDate: null,
        createdAt: DateTime(2026, 1, 3),
      ),
      _task(
        id: 2,
        title: 'Later due date',
        dueDate: DateTime(2026, 1, 20),
        createdAt: DateTime(2026, 1, 1),
      ),
      _task(
        id: 3,
        title: 'Earlier due date',
        dueDate: DateTime(2026, 1, 10),
        createdAt: DateTime(2026, 1, 2),
      ),
    ];

    expect(
      sortTasks(tasks, TaskSortOrder.dueDateAscending).map((task) => task.id),
      [3, 2, 1],
    );
    expect(
      sortTasks(tasks, TaskSortOrder.dueDateDescending).map((task) => task.id),
      [2, 3, 1],
    );
    expect(
      sortTasks(tasks, TaskSortOrder.createdAtAscending).map((task) => task.id),
      [2, 3, 1],
    );
    expect(
      sortTasks(
        tasks,
        TaskSortOrder.createdAtDescending,
      ).map((task) => task.id),
      [1, 3, 2],
    );
  });

  test('deadline insights separate overdue, upcoming, and calendar tasks', () {
    final now = DateTime(2026, 1, 10, 12);
    final tasks = [
      _task(id: 1, title: 'Overdue', dueDate: DateTime(2026, 1, 9)),
      _task(id: 2, title: 'Today', dueDate: DateTime(2026, 1, 10, 18)),
      _task(id: 3, title: 'Next week', dueDate: DateTime(2026, 1, 17)),
      _task(
        id: 4,
        title: 'Completed',
        dueDate: DateTime(2026, 1, 11),
        status: TaskStatus.completed,
      ),
      _task(id: 5, title: 'Later', dueDate: DateTime(2026, 1, 20)),
    ];

    expect(overdueTasks(tasks, now: now).map((task) => task.id), [1]);
    expect(
      upcomingTasks(tasks, now: now).map((task) => task.id),
      [2, 3],
    );
    expect(tasksDueOn(tasks, DateTime(2026, 1, 10)).map((task) => task.id), [
      2,
    ]);
  });

  testWidgets('calendar date selection reports the selected day', (
    tester,
  ) async {
    DateTime? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCalendarGrid(
            month: DateTime(2026, 1),
            selectedDate: DateTime(2026, 1, 1),
            tasks: [_task(id: 1, title: 'Due', dueDate: DateTime(2026, 1, 14))],
            onDateSelected: (date) => selected = date,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('calendar-date-2026-1-14')));
    expect(selected, DateTime(2026, 1, 14));
  });

  testWidgets('settings switch updates the app theme and palette', (
    tester,
  ) async {
    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: teamTaskThemeMode,
        builder: (context, mode, _) => MaterialApp(
          theme: buildTeamTaskTheme(),
          darkTheme: buildTeamTaskTheme(brightness: Brightness.dark),
          themeMode: mode,
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    expect(
      Theme.of(tester.element(find.text('Dark theme'))).brightness,
      Brightness.light,
    );
    final lightSurface = TaskColors.surface;

    await tester.tap(find.widgetWithText(SwitchListTile, 'Dark theme'));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('Dark theme'))).brightness,
      Brightness.dark,
    );
    expect(TaskColors.surface, isNot(lightSurface));
    expect(teamTaskThemeMode.value, ThemeMode.dark);
  });

  test(
    'unauthorized requests clear the persisted session and rethrow',
    () async {
      final storage = _MemoryAuthStorage();
      final auth = FlutterAuthSessionManager(storage: storage);
      final authInfo = AuthSuccess.fromJson({
        'authStrategy': 'jwt',
        'token': 'access-token',
        'refreshToken': 'refresh-token',
        'authUserId': '00000000-0000-4000-8000-000000000001',
        'scopeNames': <String>[],
      });
      await auth.updateSignedInUser(authInfo);
      final restoredAuth = FlutterAuthSessionManager(storage: storage);
      await restoredAuth.restore();
      expect(restoredAuth.isAuthenticated, isTrue);

      await expectLater(
        runAuthenticatedRequest(restoredAuth, () async {
          throw ServerpodClientUnauthorized();
        }),
        throwsA(isA<ServerpodClientUnauthorized>()),
      );

      expect(restoredAuth.isAuthenticated, isFalse);
      expect(await storage.get(), isNull);
    },
  );
}

Task _task({
  required int id,
  required String title,
  DateTime? dueDate,
  DateTime? createdAt,
  TaskStatus status = TaskStatus.pending,
}) {
  final created = createdAt ?? DateTime(2026, 1, 1);
  return Task.fromJson({
    'id': id,
    'title': title,
    'priority': TaskPriority.medium.toJson(),
    'status': status.toJson(),
    'dueDate': dueDate?.toIso8601String(),
    'createdAt': created.toIso8601String(),
    'updatedAt': created.toIso8601String(),
    'userId': '00000000-0000-4000-8000-000000000001',
  });
}

class _MemoryAuthStorage implements ClientAuthSuccessStorage {
  AuthSuccess? _value;

  @override
  Future<AuthSuccess?> get() async => _value;

  @override
  Future<void> set(AuthSuccess? data) async {
    _value = data;
  }
}
