import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/family_task_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given FamilyTaskEndpoint and FamilyTaskService', (
    sessionBuilder,
    endpoints,
  ) {
    final taskService = FamilyTaskService();

    Future<AppUser> getAppUser(SignedInUser user) async {
      final session = sessionBuilder.build();
      final appUser = await AppUser.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(user.authUserId),
      );
      return appUser!;
    }

    test('when unauthenticated then calls are rejected', () async {
      await expectLater(
        endpoints.familyTask.listByFamily(
          sessionBuilder,
          UuidValue.fromString('00000000-0000-4000-8000-000000000000'),
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'when caller is not a member of the group then access is forbidden',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);

        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Alice',
        );

        await expectLater(
          endpoints.familyTask.listByFamily(bob.session, group.id!),
          throwsA(isA<ForbiddenException>()),
        );
      },
    );

    test('when member lists tasks then returns family tasks', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Hạnh Phúc',
      );
      final aliceAppUser = await getAppUser(alice);

      final session = sessionBuilder.build();
      await taskService.create(
        session,
        FamilyTask(
          name: 'Mua thực phẩm',
          description: 'Mua thịt bò và rau cải',
          items: [],
          familyGroupId: group.id!,
          assignedToId: aliceAppUser.id!,
          createById: aliceAppUser.id!,
        ),
        creatorAppUserId: aliceAppUser.id!,
      );

      final tasks = await endpoints.familyTask.listByFamily(
        alice.session,
        group.id!,
      );

      expect(tasks, hasLength(1));
      expect(tasks.first.name, 'Mua thực phẩm');
      expect(tasks.first.familyGroupId, group.id);
    });

    test('when getById then returns task details', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Vui Vẻ',
      );
      final aliceAppUser = await getAppUser(alice);

      final session = sessionBuilder.build();
      final created = await taskService.create(
        session,
        FamilyTask(
          name: 'Rửa bát',
          items: [],
          familyGroupId: group.id!,
          assignedToId: aliceAppUser.id!,
          createById: aliceAppUser.id!,
        ),
        creatorAppUserId: aliceAppUser.id!,
      );

      final detail = await endpoints.familyTask.getById(
        alice.session,
        created.id!,
      );

      expect(detail.id, created.id);
      expect(detail.name, 'Rửa bát');
    });

    test('when updating task then updates are persisted', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Thân Yêu',
      );
      final aliceAppUser = await getAppUser(alice);

      final session = sessionBuilder.build();
      final created = await taskService.create(
        session,
        FamilyTask(
          name: 'Dọn nhà',
          description: 'Quét phòng khách',
          items: [],
          familyGroupId: group.id!,
          assignedToId: aliceAppUser.id!,
          createById: aliceAppUser.id!,
        ),
        creatorAppUserId: aliceAppUser.id!,
      );

      final updated = await endpoints.familyTask.update(
        alice.session,
        created.copyWith(name: 'Dọn nhà và lau sàn'),
      );

      expect(updated.name, 'Dọn nhà và lau sàn');
    });

    test(
      'when updating task with assignee outside group then validation error',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final stranger = await signedInAs(sessionBuilder);

        final group = await endpoints.familyGroup.create(
          alice.session,
          'Gia đình A',
        );
        final aliceAppUser = await getAppUser(alice);

        // Stranger gọi một API để có AppUser record
        await endpoints.familyGroup.listMine(stranger.session);
        final strangerAppUser = await getAppUser(stranger);

        final session = sessionBuilder.build();
        final created = await taskService.create(
          session,
          FamilyTask(
            name: 'Nấu cơm',
            items: [],
            familyGroupId: group.id!,
            assignedToId: aliceAppUser.id!,
            createById: aliceAppUser.id!,
          ),
          creatorAppUserId: aliceAppUser.id!,
        );

        await expectLater(
          endpoints.familyTask.update(
            alice.session,
            created.copyWith(assignedToId: strangerAppUser.id),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test('when deleting task then it is removed', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình B',
      );
      final aliceAppUser = await getAppUser(alice);

      final session = sessionBuilder.build();
      final created = await taskService.create(
        session,
        FamilyTask(
          name: 'Gấp quần áo',
          items: [],
          familyGroupId: group.id!,
          assignedToId: aliceAppUser.id!,
          createById: aliceAppUser.id!,
        ),
        creatorAppUserId: aliceAppUser.id!,
      );

      final result = await endpoints.familyTask.delete(
        alice.session,
        created.id!,
      );
      expect(result, isTrue);

      await expectLater(
        endpoints.familyTask.getById(alice.session, created.id!),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
