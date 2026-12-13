import 'dart:convert';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'clothing_item.dart';
import 'clothing_order.dart';
import 'customer_profile.dart';

class OrderLocalStore {
  OrderLocalStore({this.databasePath});

  final String? databasePath;
  static Future<Database>? _database;
  Future<Database>? _instanceDatabase;

  Future<Database> get _db => databasePath == null
      ? _database ??= _openDatabase()
      : _instanceDatabase ??= _openDatabase(databasePath!);

  static Future<Database> _openDatabase([String? customPath]) async {
    final databasePath =
        customPath ?? path.join(await getDatabasesPath(), 'fatla.db');
    return openDatabase(
      databasePath,
      version: 3,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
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
            items TEXT NOT NULL,
            tailor_archived_at TEXT,
            is_remote_deleted INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (account_id, id)
          )
        ''');
        await db.execute('''
          CREATE TABLE order_photos (
            account_id TEXT NOT NULL,
            path TEXT NOT NULL,
            order_id TEXT NOT NULL,
            bytes BLOB NOT NULL,
            PRIMARY KEY (account_id, path),
            FOREIGN KEY (account_id, order_id)
              REFERENCES orders (account_id, id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE customer_profiles (
            account_id TEXT PRIMARY KEY,
            customer_number INTEGER NOT NULL,
            display_name TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE tailor_counts (
            account_id TEXT PRIMARY KEY,
            registered_customers INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE sync_state (
            account_id TEXT NOT NULL,
            audience TEXT NOT NULL,
            synced_at TEXT NOT NULL,
            PRIMARY KEY (account_id, audience)
          )
        ''');
        await db.execute('''
          CREATE TABLE completed_items (
            account_id TEXT NOT NULL,
            order_id TEXT NOT NULL,
            item_id TEXT NOT NULL,
            PRIMARY KEY (account_id, order_id, item_id),
            FOREIGN KEY (account_id, order_id)
              REFERENCES orders (account_id, id) ON DELETE CASCADE
          )
        ''');
        await db.execute(
          'CREATE INDEX orders_account_created_idx '
          'ON orders (account_id, created_at DESC)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE orders ADD COLUMN items TEXT NOT NULL DEFAULT '[]'",
          );
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE completed_items (
              account_id TEXT NOT NULL,
              order_id TEXT NOT NULL,
              item_id TEXT NOT NULL,
              PRIMARY KEY (account_id, order_id, item_id),
              FOREIGN KEY (account_id, order_id)
                REFERENCES orders (account_id, id) ON DELETE CASCADE
            )
          ''');
        }
      },
    );
  }

  Future<List<ClothingOrder>> loadOrders(String accountId) async {
    final rows = await (await _db).query(
      'orders',
      where: 'account_id = ?',
      whereArgs: [accountId],
      orderBy: 'created_at DESC',
    );
    final completedRows = await (await _db).query(
      'completed_items',
      columns: ['order_id', 'item_id'],
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
    final completedByOrder = <String, Set<String>>{};
    for (final row in completedRows) {
      completedByOrder
          .putIfAbsent(row['order_id'] as String, () => <String>{})
          .add(row['item_id'] as String);
    }
    return rows.map((row) {
      final order = _orderFromRow(row);
      return order.copyWith(
        completedItemIds: completedByOrder[order.id] ?? const {},
      );
    }).toList();
  }

  Future<void> setItemCompleted(
    String accountId,
    String orderId,
    String itemId,
    bool completed,
  ) async {
    final db = await _db;
    if (completed) {
      await db.insert('completed_items', {
        'account_id': accountId,
        'order_id': orderId,
        'item_id': itemId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.delete(
        'completed_items',
        where: 'account_id = ? AND order_id = ? AND item_id = ?',
        whereArgs: [accountId, orderId, itemId],
      );
    }
  }

  Future<Uint8List?> photoBytes(String accountId, String photoPath) async {
    final rows = await (await _db).query(
      'order_photos',
      columns: ['bytes'],
      where: 'account_id = ? AND path = ?',
      whereArgs: [accountId, photoPath],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['bytes'] as Uint8List;
  }

  Future<void> saveOrders(
    String accountId,
    List<ClothingOrder> orders, {
    Map<String, Uint8List> photos = const {},
    bool removeMissing = false,
    bool markMissingRemoteDeleted = false,
  }) async {
    final db = await _db;
    await db.transaction((txn) async {
      if (removeMissing || markMissingRemoteDeleted) {
        final existing = await txn.query(
          'orders',
          columns: ['id'],
          where: 'account_id = ?',
          whereArgs: [accountId],
        );
        final remoteIds = orders.map((order) => order.id).toSet();
        for (final row in existing) {
          final id = row['id'] as String;
          if (!remoteIds.contains(id) && removeMissing) {
            await txn.delete(
              'orders',
              where: 'account_id = ? AND id = ?',
              whereArgs: [accountId, id],
            );
          } else if (!remoteIds.contains(id) && markMissingRemoteDeleted) {
            await txn.update(
              'orders',
              {'is_remote_deleted': 1},
              where: 'account_id = ? AND id = ?',
              whereArgs: [accountId, id],
            );
          }
        }
      }
      for (final order in orders) {
        final values = _orderToRow(accountId, order);
        await txn.insert(
          'orders',
          values,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        await txn.update(
          'orders',
          values,
          where: 'account_id = ? AND id = ?',
          whereArgs: [accountId, order.id],
        );
        for (final photoPath in order.imagePaths) {
          final bytes = photos[photoPath];
          if (bytes == null) continue;
          await txn.insert('order_photos', {
            'account_id': accountId,
            'path': photoPath,
            'order_id': order.id,
            'bytes': bytes,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }
    });
  }

  Future<void> removeOrder(String accountId, String orderId) async {
    await (await _db).delete(
      'orders',
      where: 'account_id = ? AND id = ?',
      whereArgs: [accountId, orderId],
    );
  }

  Future<CustomerProfile?> loadProfile(String accountId) async {
    final rows = await (await _db).query(
      'customer_profiles',
      where: 'account_id = ?',
      whereArgs: [accountId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return CustomerProfile(
      userId: accountId,
      customerNumber: row['customer_number'] as int,
      displayName: row['display_name'] as String,
    );
  }

  Future<void> saveProfile(CustomerProfile profile) async {
    await (await _db).insert('customer_profiles', {
      'account_id': profile.userId,
      'customer_number': profile.customerNumber,
      'display_name': profile.displayName,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int?> loadRegisteredCount(String accountId) async {
    final rows = await (await _db).query(
      'tailor_counts',
      where: 'account_id = ?',
      whereArgs: [accountId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['registered_customers'] as int;
  }

  Future<bool> hasSynced(String accountId, String audience) async {
    final rows = await (await _db).query(
      'sync_state',
      columns: ['synced_at'],
      where: 'account_id = ? AND audience = ?',
      whereArgs: [accountId, audience],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> markSynced(String accountId, String audience) async {
    await (await _db).insert('sync_state', {
      'account_id': accountId,
      'audience': audience,
      'synced_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> saveRegisteredCount(String accountId, int count) async {
    await (await _db).insert('tailor_counts', {
      'account_id': accountId,
      'registered_customers': count,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Map<String, Object?> _orderToRow(
    String accountId,
    ClothingOrder order,
  ) => {
    'account_id': accountId,
    'id': order.id,
    'customer_name': order.customerName,
    'customer_number': order.customerNumber,
    'item_name': order.itemName,
    'details': order.details,
    'status': order.status,
    'created_at': order.createdAt.toUtc().toIso8601String(),
    'image_paths': jsonEncode(order.imagePaths),
    'items': jsonEncode(order.items.map((item) => item.toJson()).toList()),
    'tailor_archived_at': order.tailorArchivedAt?.toUtc().toIso8601String(),
    'is_remote_deleted': order.isRemoteDeleted ? 1 : 0,
  };

  static ClothingOrder _orderFromRow(Map<String, Object?> row) => ClothingOrder(
    id: row['id'] as String,
    customerName: row['customer_name'] as String,
    customerNumber: row['customer_number'] as int?,
    itemName: row['item_name'] as String,
    details: row['details'] as String,
    status: row['status'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
    imagePaths: (jsonDecode(row['image_paths'] as String) as List<dynamic>)
        .map((value) => value as String)
        .toList(),
    items: (jsonDecode(row['items'] as String) as List<dynamic>)
        .map((value) => ClothingItem.fromJson(value as Map<String, dynamic>))
        .toList(),
    tailorArchivedAt: row['tailor_archived_at'] == null
        ? null
        : DateTime.parse(row['tailor_archived_at'] as String),
    isRemoteDeleted: (row['is_remote_deleted'] as int) == 1,
  );
}
