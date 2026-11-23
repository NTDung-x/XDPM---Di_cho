import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given MealRecipeEndpoint', (sessionBuilder, endpoints) {
    Future<FoodItem> seedFood(String name) {
      final session = sessionBuilder.build();
      return FoodItem.db.insertRow(session, FoodItem(name: name));
    }

    MealRecipe recipeOf(
      List<FoodItemInstance> ingredients, [
      List<String> steps = const ['Nấu chín'],
    ]) {
      return MealRecipe(
        ingredients: ingredients,
        step: [for (final s in steps) MealRecipeStep(description: s)],
      );
    }

    test('when unauthenticated then calls are rejected', () async {
      await expectLater(
        endpoints.mealRecipe.list(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('when creating then ingredients use data from the database', () async {
      final egg = await seedFood('Egg');
      final user = await signedInAs(sessionBuilder);

      final created = await endpoints.mealRecipe.create(
        user.session,
        recipeOf(
          [
            // Client gửi tên giả; server phải ghi đè bằng dữ liệu thật.
            FoodItemInstance(
              foodItem: FoodItem(id: egg.id, name: 'FAKE'),
              quantity: 2,
            ),
          ],
          ['  Đập trứng  '],
        ),
      );

      expect(created.id, isNotNull);
      expect(created.ingredients.single.foodItem!.name, 'Egg');
      expect(created.ingredients.single.quantity, 2);
      expect(created.step.single.description, 'Đập trứng');
      expect(
        (await endpoints.mealRecipe.getById(user.session, created.id!)).id,
        created.id,
      );
    });

    final missingId = UuidValue.fromString(
      '00000000-0000-4000-8000-000000000000',
    );

    test('when food does not exist then validation error', () async {
      final user = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.mealRecipe.create(
          user.session,
          recipeOf([
            FoodItemInstance(
              foodItem: FoodItem(id: missingId, name: 'Ghost'),
              quantity: 1,
            ),
          ]),
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test(
      'when FoodItemInstance has no food or bad quantity then validation error',
      () async {
        final egg = await seedFood('Egg');
        final user = await signedInAs(sessionBuilder);

        for (final bad in [
          FoodItemInstance(quantity: 1),
          FoodItemInstance(foodItem: egg, quantity: 0),
          FoodItemInstance(foodItem: egg, quantity: -1),
        ]) {
          await expectLater(
            endpoints.mealRecipe.create(user.session, recipeOf([bad])),
            throwsA(isA<ValidationException>()),
          );
        }
      },
    );

    test(
      'when ingredients or steps are empty/blank then validation error',
      () async {
        final egg = await seedFood('Egg');
        final user = await signedInAs(sessionBuilder);
        final ok = FoodItemInstance(foodItem: egg, quantity: 1);

        for (final bad in [
          recipeOf([]),
          recipeOf([ok], []),
          recipeOf([ok], ['   ']),
        ]) {
          await expectLater(
            endpoints.mealRecipe.create(user.session, bad),
            throwsA(isA<ValidationException>()),
          );
        }
      },
    );

    test('when too many steps then validation error', () async {
      final egg = await seedFood('Egg');
      final user = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.mealRecipe.create(
          user.session,
          recipeOf(
            [FoodItemInstance(foodItem: egg, quantity: 1)],
            List.filled(101, 'Bước'),
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('when recipe does not exist then not found', () async {
      final user = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.mealRecipe.getById(user.session, missingId),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('when listing then newest recipe comes first', () async {
      final egg = await seedFood('Egg');
      final user = await signedInAs(sessionBuilder);
      final first = await endpoints.mealRecipe.create(
        user.session,
        recipeOf([FoodItemInstance(foodItem: egg, quantity: 1)], ['Một']),
      );
      final second = await endpoints.mealRecipe.create(
        user.session,
        recipeOf([FoodItemInstance(foodItem: egg, quantity: 1)], ['Hai']),
      );

      final list = await endpoints.mealRecipe.list(user.session, limit: 10);

      expect(list.map((r) => r.id), [second.id, first.id]);
    });
  });
}
