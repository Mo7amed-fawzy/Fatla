import 'dart:io';
import 'dart:typed_data';

import 'package:fatla/src/orders/clothing_order.dart';
import 'package:fatla/src/orders/clothing_item.dart';
import 'package:fatla/src/orders/order_local_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'tailor keeps closed order and photo until deleting local archive',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'fatla-local-test-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final store = OrderLocalStore(
        databasePath: path.join(directory.path, 'fatla.db'),
      );
      final order = ClothingOrder(
        id: 'order-1',
        customerName: 'عميل تجريبي',
        customerNumber: 1,
        itemName: 'قميص',
        details: 'تعديل الكم',
        status: 'delivered',
        createdAt: DateTime.utc(2026, 11, 29),
        imagePaths: const ['customer-1/order-1/photo.jpg'],
        items: const [
          ClothingItem(
            id: 'item-1',
            name: 'قميص',
            details: 'تعديل الكم',
            imagePaths: ['customer-1/order-1/photo.jpg'],
          ),
          ClothingItem(id: 'item-2', name: 'جاكت', details: 'خياطة القطع'),
        ],
        tailorArchivedAt: DateTime.utc(2026, 11, 29),
      );
      final photo = Uint8List.fromList([1, 2, 3]);

      await store.saveOrders(
        'tailor-1',
        [order],
        photos: {'customer-1/order-1/photo.jpg': photo},
        markMissingRemoteDeleted: true,
      );
      await store.saveOrders('tailor-1', [], markMissingRemoteDeleted: true);

      final archived = await store.loadOrders('tailor-1');
      expect(archived.single.isRemoteDeleted, isTrue);
      expect(archived.single.items.length, 2);
      expect(archived.single.items.last.name, 'جاكت');
      expect(
        await store.photoBytes('tailor-1', 'customer-1/order-1/photo.jpg'),
        photo,
      );

      await store.removeOrder('tailor-1', order.id);
      expect(await store.loadOrders('tailor-1'), isEmpty);
      expect(
        await store.photoBytes('tailor-1', 'customer-1/order-1/photo.jpg'),
        isNull,
      );
    },
  );

  test('customer refresh removes orders missing from Supabase', () async {
    final directory = await Directory.systemTemp.createTemp(
      'fatla-local-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final store = OrderLocalStore(
      databasePath: path.join(directory.path, 'fatla.db'),
    );
    final order = ClothingOrder(
      id: 'order-2',
      customerName: 'عميل تجريبي',
      customerNumber: 2,
      itemName: 'بنطلون',
      details: '',
      status: 'pending',
      createdAt: DateTime.utc(2026, 11, 29),
    );

    await store.saveOrders('customer-2', [order]);
    await store.saveOrders('customer-2', [], removeMissing: true);

    expect(await store.loadOrders('customer-2'), isEmpty);
  });

  test(
    'completed items survive refresh and stay private to tailor cache',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'fatla-items-test-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final store = OrderLocalStore(
        databasePath: path.join(directory.path, 'fatla.db'),
      );
      final order = ClothingOrder(
        id: 'order-checklist',
        customerName: 'عميل تجريبي',
        customerNumber: 4,
        itemName: 'قطعتان',
        details: '',
        status: 'in_progress',
        createdAt: DateTime.utc(2026, 12, 13),
        items: const [
          ClothingItem(id: 'first', name: 'قميص', details: 'تضييق'),
          ClothingItem(id: 'second', name: 'بنطلون', details: 'تقصير'),
        ],
      );

      await store.saveOrders('tailor', [order]);
      await store.saveOrders('customer', [order]);
      await store.setItemCompleted('tailor', order.id, 'first', true);
      await store.saveOrders('tailor', [order]);

      expect((await store.loadOrders('tailor')).single.completedItemIds, {
        'first',
      });
      expect(
        (await store.loadOrders('customer')).single.completedItemIds,
        isEmpty,
      );

      await store.setItemCompleted('tailor', order.id, 'first', false);
      expect(
        (await store.loadOrders('tailor')).single.completedItemIds,
        isEmpty,
      );
    },
  );

  test('upgrades a saved order from the earlier local database', () async {
    final directory = await Directory.systemTemp.createTemp(
      'fatla-upgrade-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final databasePath = path.join(directory.path, 'fatla.db');
    final oldDatabase = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE orders (
            account_id TEXT NOT NULL,
            id TEXT NOT NULL,
            customer_name TEXT NOT NULL,
            customer_number INTEGER,
            item_name TEXT NOT NULL,
            details TEXT NOT NULL,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL,
            image_paths TEXT NOT NULL,
            tailor_archived_at TEXT,
            is_remote_deleted INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (account_id, id)
          )
        ''');
      },
    );
    await oldDatabase.insert('orders', {
      'account_id': 'customer-3',
      'id': 'order-3',
      'customer_name': 'عميل قديم',
      'customer_number': 3,
      'item_name': 'بنطلون',
      'details': 'تقصير الرجل',
      'status': 'pending',
      'created_at': DateTime.utc(2026, 11, 29).toIso8601String(),
      'image_paths': '[]',
    });
    await oldDatabase.close();

    final orders = await OrderLocalStore(
      databasePath: databasePath,
    ).loadOrders('customer-3');

    expect(orders.single.displayItems.single.name, 'بنطلون');
    expect(orders.single.displayItems.single.details, 'تقصير الرجل');
  });
}
