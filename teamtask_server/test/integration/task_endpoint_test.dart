import 'package:teamtask_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Task endpoint', (sessionBuilder, endpoints) {
    final owner = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        '00000000-0000-4000-8000-000000000001',
        {},
      ),
    );
    final otherUser = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        '00000000-0000-4000-8000-000000000002',
        {},
      ),
    );
    final unauthenticated = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.unauthenticated(),
    );

    test(
      'when unauthenticated then every task operation is rejected',
      () async {
        final operations = <Future<void> Function()>[
          () async {
            await endpoints.task.createTask(
              unauthenticated,
              'Task',
              null,
              TaskPriority.low,
              null,
            );
          },
          () async {
            await endpoints.task.getMyTasks(unauthenticated);
          },
          () async {
            await endpoints.task.getTaskById(unauthenticated, 1);
          },
          () async {
            await endpoints.task.updateTask(
              unauthenticated,
              1,
              'Task',
              null,
              TaskPriority.low,
              TaskStatus.pending,
              null,
            );
          },
          () async {
            await endpoints.task.deleteTask(unauthenticated, 1);
          },
          () async {
            await endpoints.task.toggleTaskStatus(unauthenticated, 1);
          },
          () async {
            await endpoints.task.searchTasks(unauthenticated, 'Task');
          },
          () async {
            await endpoints.task.filterTasks(unauthenticated);
          },
          () async {
            await endpoints.task.getTaskStatistics(unauthenticated);
          },
        ];

        for (final operation in operations) {
          await expectLater(
            operation(),
            throwsA(isA<ServerpodUnauthenticatedException>()),
          );
        }
      },
    );

    test(
      'when managing a task then operations stay scoped to its owner',
      () async {
        final task = await endpoints.task.createTask(
          owner,
          '  Draft plan  ',
          '  First version  ',
          TaskPriority.low,
          null,
        );

        expect(task.title, 'Draft plan');
        expect(task.description, 'First version');
        expect(task.status, TaskStatus.pending);
        expect(task.userId.toString(), '00000000-0000-4000-8000-000000000001');
        expect(await endpoints.task.getMyTasks(otherUser), isEmpty);
        await expectTaskError(
          endpoints.task.getTaskById(otherUser, task.id!),
          'notFound',
        );
        await expectTaskError(
          endpoints.task.updateTask(
            otherUser,
            task.id!,
            'Unauthorized update',
            null,
            TaskPriority.high,
            TaskStatus.completed,
            null,
          ),
          'notFound',
        );
        await expectTaskError(
          endpoints.task.deleteTask(otherUser, task.id!),
          'notFound',
        );
        await expectTaskError(
          endpoints.task.toggleTaskStatus(otherUser, task.id!),
          'notFound',
        );
        expect(await endpoints.task.searchTasks(otherUser, 'Draft'), isEmpty);
        expect(
          await endpoints.task.filterTasks(
            otherUser,
            priority: TaskPriority.low,
          ),
          isEmpty,
        );
        expect(
          (await endpoints.task.getTaskStatistics(otherUser)).total,
          0,
        );
        final stillOwned = await endpoints.task.getTaskById(owner, task.id!);
        expect(stillOwned.title, 'Draft plan');
        expect(stillOwned.status, TaskStatus.pending);

        final updated = await endpoints.task.updateTask(
          owner,
          task.id!,
          'Revised plan',
          null,
          TaskPriority.high,
          TaskStatus.inProgress,
          DateTime.utc(2027, 1, 15),
        );
        expect(updated.title, 'Revised plan');
        expect(updated.description, isNull);
        expect(updated.priority, TaskPriority.high);
        expect(updated.status, TaskStatus.inProgress);

        final completed = await endpoints.task.toggleTaskStatus(
          owner,
          task.id!,
        );
        expect(completed.status, TaskStatus.completed);
        final reopened = await endpoints.task.toggleTaskStatus(owner, task.id!);
        expect(reopened.status, TaskStatus.pending);

        await endpoints.task.deleteTask(owner, task.id!);
        await expectTaskError(
          endpoints.task.getTaskById(owner, task.id!),
          'notFound',
        );
      },
    );

    test(
      'when searching and filtering then statistics only include owner tasks',
      () async {
        final pastDue = DateTime.now().toUtc().subtract(
          const Duration(days: 1),
        );
        final futureDue = DateTime.now().toUtc().add(const Duration(days: 1));
        final first = await endpoints.task.createTask(
          owner,
          'Write launch plan',
          null,
          TaskPriority.high,
          pastDue,
        );
        final second = await endpoints.task.createTask(
          owner,
          'Review launch plan',
          null,
          TaskPriority.high,
          futureDue,
        );
        final third = await endpoints.task.createTask(
          owner,
          'Prepare lunch',
          'Launch discussion is only in this description.',
          TaskPriority.low,
          null,
        );
        await endpoints.task.updateTask(
          owner,
          second.id!,
          second.title,
          second.description,
          second.priority,
          TaskStatus.inProgress,
          second.dueDate,
        );
        await endpoints.task.updateTask(
          owner,
          third.id!,
          third.title,
          third.description,
          third.priority,
          TaskStatus.completed,
          third.dueDate,
        );
        await endpoints.task.createTask(
          otherUser,
          'Private launch plan',
          null,
          TaskPriority.high,
          pastDue,
        );

        final searchResults = await endpoints.task.searchTasks(owner, 'launch');
        expect(
          searchResults.map((task) => task.id),
          containsAll([first.id, second.id]),
        );
        expect(searchResults, hasLength(2));
        expect(
          await endpoints.task.searchTasks(owner, 'discussion'),
          isEmpty,
        );

        final filtered = await endpoints.task.filterTasks(
          owner,
          priority: TaskPriority.high,
          status: TaskStatus.inProgress,
          dueDateFrom: pastDue.subtract(const Duration(days: 1)),
          dueDateTo: futureDue.add(const Duration(days: 1)),
        );
        expect(filtered.map((task) => task.id), [second.id]);

        final statistics = await endpoints.task.getTaskStatistics(owner);
        expect(statistics.total, 3);
        expect(statistics.pending, 1);
        expect(statistics.inProgress, 1);
        expect(statistics.completed, 1);
        expect(statistics.overdue, 1);
      },
    );

    test(
      'when task input is invalid then a validation error is returned',
      () async {
        await expectTaskError(
          endpoints.task.createTask(
            owner,
            '   ',
            null,
            TaskPriority.medium,
            null,
          ),
          'validation',
        );

        await expectTaskError(
          endpoints.task.filterTasks(
            owner,
            dueDateFrom: DateTime.utc(2027, 2, 1),
            dueDateTo: DateTime.utc(2027, 1, 1),
          ),
          'validation',
        );
      },
    );
  });
}

Future<void> expectTaskError(Future<Object?> call, String code) async {
  await expectLater(
    call,
    throwsA(isA<TaskException>().having((error) => error.code, 'code', code)),
  );
}
