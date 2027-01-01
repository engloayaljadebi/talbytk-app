import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/cart/data/datasources/local/cart_local_datasource.dart';

void main() {
  test('concurrent resolveCurrentCartId creates only one default cart per user', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final ds = CartLocalDataSource(db, ownerUserId: 'user-a');

    final ids = await Future.wait<String?>(<Future<String?>>[
      ds.resolveCurrentCartId(),
      ds.resolveCurrentCartId(),
      ds.resolveCurrentCartId(),
    ]);

    expect(ids.whereType<String>().toSet(), hasLength(1));

    final carts = await ds.listCarts();
    expect(carts, hasLength(1));
    expect(carts.single.id, ids.first);
    expect(carts.single.name, 'طلبية المحل');
  });

  test('default cart creation remains isolated across different users', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final dsA = CartLocalDataSource(db, ownerUserId: 'user-a');
    final dsB = CartLocalDataSource(db, ownerUserId: 'user-b');

    final idA = await dsA.resolveCurrentCartId();
    final idB = await dsB.resolveCurrentCartId();

    expect(idA, isNot(idB));
    expect((await dsA.listCarts()).single.id, idA);
    expect((await dsB.listCarts()).single.id, idB);
  });
}
