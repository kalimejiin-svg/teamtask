import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_client/serverpod_client.dart' as serverpod_client;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as auth_core_client;
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:teamtask_client/teamtask_client.dart' as teamtask_client;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  var sentVerificationCode = '';

  withServerpod(
    'Given email authentication',
    (sessionBuilder, endpoints) {
      Serverpod.instance.initializeAuthServices(
        tokenManagerBuilders: [JwtConfigFromPasswords()],
        identityProviderBuilders: [
          EmailIdpConfigFromPasswords(
            registrationVerificationCodeGenerator: () => '12345678',
            sendRegistrationVerificationCode:
                (
                  session, {
                  required email,
                  required accountRequestId,
                  required verificationCode,
                  required transaction,
                }) {
                  sentVerificationCode = verificationCode;
                },
          ),
        ],
      );

      test(
        'registers, verifies email, signs in, and rejects invalid credentials',
        () async {
          final email =
              'auth-workflow-${DateTime.now().microsecondsSinceEpoch}@example.com';
          final password = 'TeamTask-Integration-Password-1!';

          final requestId = await endpoints.emailIdp.startRegistration(
            sessionBuilder,
            email: email,
          );
          expect(sentVerificationCode, '12345678');

          final registrationToken = await endpoints.emailIdp
              .verifyRegistrationCode(
                sessionBuilder,
                accountRequestId: requestId,
                verificationCode: sentVerificationCode,
              );
          final registration = await endpoints.emailIdp.finishRegistration(
            sessionBuilder,
            registrationToken: registrationToken,
            password: password,
          );

          await expectLater(
            endpoints.emailIdp.login(
              sessionBuilder,
              email: email,
              password: 'incorrect-password',
            ),
            throwsA(
              isA<EmailAccountLoginException>().having(
                (error) => error.reason,
                'reason',
                EmailAccountLoginExceptionReason.invalidCredentials,
              ),
            ),
          );

          final login = await endpoints.emailIdp.login(
            sessionBuilder,
            email: email,
            password: password,
          );
          expect(login.authUserId, registration.authUserId);
          expect(login.token, isNotEmpty);
          expect(login.refreshToken, isNotEmpty);

          final client = teamtask_client.Client(
            'http://localhost:${Serverpod.instance.config.apiServer.port}/',
          )..authKeyProvider = _StaticAuthKeyProvider(login.token);
          try {
            final changedProfile = await client.profile.changeFullName(
              'TeamTask Integration User',
            );
            expect(changedProfile.fullName, 'TeamTask Integration User');
            expect(
              (await client.modules.serverpod_auth_core.userProfileInfo.get())
                  .fullName,
              'TeamTask Integration User',
            );

            final serverUrl =
                'http://localhost:${Serverpod.instance.config.apiServer.port}/';
            final dueDate = DateTime.now().toUtc().add(
              const Duration(days: 2),
            );
            final created = await client.task.createTask(
              'Generated client task',
              'End-to-end client request',
              teamtask_client.TaskPriority.high,
              dueDate,
            );
            expect(created.userId.toString(), login.authUserId.toString());

            final listed = await client.task.getMyTasks();
            expect(listed.map((task) => task.id), contains(created.id));
            expect(
              await client.task.getTaskById(created.id!),
              predicate<teamtask_client.Task>(
                (task) => task.title == 'Generated client task',
              ),
            );

            final updated = await client.task.updateTask(
              created.id!,
              'Updated generated client task',
              'Updated through the generated client',
              teamtask_client.TaskPriority.medium,
              teamtask_client.TaskStatus.inProgress,
              dueDate,
            );
            expect(updated.status, teamtask_client.TaskStatus.inProgress);
            expect(
              (await client.task.searchTasks('Updated generated')).single.id,
              created.id,
            );
            expect(
              (await client.task.filterTasks(
                priority: teamtask_client.TaskPriority.medium,
                status: teamtask_client.TaskStatus.inProgress,
              )).single.id,
              created.id,
            );

            final completed = await client.task.toggleTaskStatus(created.id!);
            expect(completed.status, teamtask_client.TaskStatus.completed);
            final statistics = await client.task.getTaskStatistics();
            expect(statistics.total, 1);
            expect(statistics.completed, 1);

            final persistenceClient = teamtask_client.Client(serverUrl)
              ..authKeyProvider = _StaticAuthKeyProvider(login.token);
            try {
              final persistedTasks = await persistenceClient.task.getMyTasks();
              expect(
                persistedTasks.map((task) => task.id),
                contains(created.id),
              );
              expect(
                (await persistenceClient.task.getTaskById(created.id!)).title,
                'Updated generated client task',
              );
              await persistenceClient.task.deleteTask(created.id!);
              expect(await persistenceClient.task.getMyTasks(), isEmpty);
            } finally {
              persistenceClient.close();
            }

            await client.modules.serverpod_auth_core.status.signOutDevice();
            await expectLater(
              client.jwtRefresh.refreshAccessToken(
                refreshToken: login.refreshToken,
              ),
              throwsA(isA<auth_core_client.RefreshTokenNotFoundException>()),
            );
          } finally {
            client.close();
          }
        },
      );
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}

class _StaticAuthKeyProvider implements serverpod_client.ClientAuthKeyProvider {
  _StaticAuthKeyProvider(this.token);

  final String token;

  @override
  Future<String?> get authHeaderValue async =>
      serverpod_client.wrapAsBearerAuthHeaderValue(token);
}
