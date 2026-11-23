import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given FridgeItemEndpoint', (sessionBuilder, endpoints) {
    Future<FoodItem> seedFood(String name) {
      final session = sessionBuilder.build();
      return FoodItem.db.insertRow(session, FoodItem(name: name));
    }

    Future<MeasuringUnit> seedUnit(String name) async {
      final session = sessionBuilder.build();
      final id = const Uuid().v7obj();
      return MeasuringUnit.db.insertRow(
        session,
        MeasuringUnit(id: id, name: name, baseUnitId: id, scaleFactor: 1),
      );
    }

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
        endpoints.fridgeItem.listByFamily(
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
          'Nhà Alice Tủ Lạnh',
        );

        await expectLater(
          endpoints.fridgeItem.listByFamily(bob.session, group.id!),
          throwsA(isA<ForbiddenException>()),
        );
      },
    );

    test(
      'when creating fridge item with expiry then creates notifications for all current members',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);

        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Hai Người',
        );
        final aliceAppUser = await getAppUser(alice);

        // Bob cần một AppUser
        await endpoints.familyGroup.listMine(bob.session);
        final bobAppUser = await getAppUser(bob);

        // Đảm bảo Bob là thành viên
        final session = sessionBuilder.build();
        await FamilyGroupAppUser.db.insertRow(
          session,
          FamilyGroupAppUser(
            familyGroupId: group.id!,
            appUserId: bobAppUser.id!,
          ),
        );

        final milk = await seedFood('Sữa tươi');
        final bottle = await seedUnit('Hộp');
        final expiry = DateTime.now().add(const Duration(days: 7));

        final item = await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group.id!,
            foodItemId: milk.id!,
            quantity: 2.0,
            measuringUnitId: bottle.id!,
            expiry: expiry,
          ),
        );

        expect(item.id, isNotNull);
        expect(item.quantity, 2.0);

        // Kiểm tra thông báo được tạo cho cả Alice và Bob
        final notisAlice = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(aliceAppUser.id!),
        );
        final notisBob = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(bobAppUser.id!),
        );

        expect(
          notisAlice.any(
            (n) => n.description == 'Thực phẩm sắp hết hạn: Sữa tươi',
          ),
          isTrue,
        );
        expect(
          notisBob.any(
            (n) => n.description == 'Thực phẩm sắp hết hạn: Sữa tươi',
          ),
          isTrue,
        );

        // Kiểm tra thành viên vào sau KHÔNG nhận thông báo
        final charlie = await signedInAs(sessionBuilder);
        await endpoints.familyGroup.listMine(charlie.session);
        final charlieAppUser = await getAppUser(charlie);
        await FamilyGroupAppUser.db.insertRow(
          session,
          FamilyGroupAppUser(
            familyGroupId: group.id!,
            appUserId: charlieAppUser.id!,
          ),
        );

        final notisCharlie = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(charlieAppUser.id!),
        );
        expect(
          notisCharlie.where(
            (n) => n.description == 'Thực phẩm sắp hết hạn: Sữa tươi',
          ),
          isEmpty,
        );
      },
    );

    test(
      'when creating without expiry then no notifications created',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Không Hạn',
        );
        final aliceAppUser = await getAppUser(alice);
        final salt = await seedFood('Muối');
        final gram = await seedUnit('Gói');

        final item = await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group.id!,
            foodItemId: salt.id!,
            quantity: 1.0,
            measuringUnitId: gram.id!,
            expiry: null,
          ),
        );

        expect(item.id, isNotNull);

        final session = sessionBuilder.build();
        final notis = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(aliceAppUser.id!),
        );
        expect(
          notis.where((n) => n.description!.contains('Muối')),
          isEmpty,
        );
      },
    );

    test(
      'when creating with non-existent foodItemId then throws ValidationException',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Lỗi Thực Phẩm',
        );
        final bottle = await seedUnit('Chai');
        final fakeFoodId = UuidValue.fromString(
          '00000000-0000-4000-8000-000000000000',
        );

        await expectLater(
          endpoints.fridgeItem.create(
            alice.session,
            FridgeItem(
              familyId: group.id!,
              foodItemId: fakeFoodId,
              quantity: 1.0,
              measuringUnitId: bottle.id!,
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test(
      'when creating with non-existent measuringUnitId then throws ValidationException',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Lỗi Đơn Vị',
        );
        final apple = await seedFood('Táo');
        final fakeUnitId = UuidValue.fromString(
          '00000000-0000-4000-8000-000000000000',
        );

        await expectLater(
          endpoints.fridgeItem.create(
            alice.session,
            FridgeItem(
              familyId: group.id!,
              foodItemId: apple.id!,
              quantity: 1.0,
              measuringUnitId: fakeUnitId,
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test(
      'when creating with quantity <= 0 then throws ValidationException',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Số Lượng Sai',
        );
        final orange = await seedFood('Cam');
        final kg = await seedUnit('Kg');

        await expectLater(
          endpoints.fridgeItem.create(
            alice.session,
            FridgeItem(
              familyId: group.id!,
              foodItemId: orange.id!,
              quantity: 0.0,
              measuringUnitId: kg.id!,
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test(
      'when listing family fridge items then returns with relations',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Danh Sách',
        );
        final beef = await seedFood('Thịt bò');
        final gram = await seedUnit('Gram');

        await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group.id!,
            foodItemId: beef.id!,
            quantity: 500.0,
            measuringUnitId: gram.id!,
          ),
        );

        final list = await endpoints.fridgeItem.listByFamily(
          alice.session,
          group.id!,
        );

        expect(list, hasLength(1));
        expect(list.first.foodItem?.name, 'Thịt bò');
        expect(list.first.measuringUnit?.name, 'Gram');
      },
    );

    test('when getById then returns item details', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Nhà Xem Chi Tiết',
      );
      final pork = await seedFood('Thịt heo');
      final kg = await seedUnit('Kg');

      final created = await endpoints.fridgeItem.create(
        alice.session,
        FridgeItem(
          familyId: group.id!,
          foodItemId: pork.id!,
          quantity: 1.5,
          measuringUnitId: kg.id!,
        ),
      );

      final found = await endpoints.fridgeItem.getById(
        alice.session,
        created.id!,
      );
      expect(found.id, created.id);
      expect(found.quantity, 1.5);
    });

    test('when updating fridge item then updates are persisted', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Nhà Sửa Đổi',
      );
      final bread = await seedFood('Bánh mì');
      final piece = await seedUnit('Chiếc');

      final created = await endpoints.fridgeItem.create(
        alice.session,
        FridgeItem(
          familyId: group.id!,
          foodItemId: bread.id!,
          quantity: 3.0,
          measuringUnitId: piece.id!,
        ),
      );

      final updated = await endpoints.fridgeItem.update(
        alice.session,
        created.copyWith(quantity: 5.0),
      );
      expect(updated.quantity, 5.0);

      final refetched = await endpoints.fridgeItem.getById(
        alice.session,
        created.id!,
      );
      expect(refetched.quantity, 5.0);
    });

    test('when deleting fridge item then removed from DB', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Nhà Xóa',
      );
      final cheese = await seedFood('Phô mai');
      final box = await seedUnit('Hộp');

      final created = await endpoints.fridgeItem.create(
        alice.session,
        FridgeItem(
          familyId: group.id!,
          foodItemId: cheese.id!,
          quantity: 1.0,
          measuringUnitId: box.id!,
        ),
      );

      final deleted = await endpoints.fridgeItem.delete(
        alice.session,
        created.id!,
      );
      expect(deleted, isTrue);

      await expectLater(
        endpoints.fridgeItem.getById(alice.session, created.id!),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
