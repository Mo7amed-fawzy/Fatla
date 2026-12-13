import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'clothing_item.dart';
import 'clothing_order.dart';
import 'customer_profile.dart';
import 'order_input.dart';
import 'order_local_store.dart';
import 'order_photo_compressor.dart';

class OrderLimitException implements Exception {
  const OrderLimitException(this.message);

  final String message;
}

class OrderRepository {
  const OrderRepository({this.client});

  final SupabaseClient? client;

  static const _photoBucket = 'order-photos';

  SupabaseClient get _client => client ?? Supabase.instance.client;
  OrderLocalStore get _local => OrderLocalStore();
  String get _userId => _client.auth.currentUser!.id;

  Future<List<ClothingOrder>> cachedOrders() => _local.loadOrders(_userId);

  Future<CustomerProfile?> cachedProfile() => _local.loadProfile(_userId);

  Future<int?> cachedCustomerCount() => _local.loadRegisteredCount(_userId);

  Future<bool> hasCustomerSnapshot() => _local.hasSynced(_userId, 'customer');

  Future<bool> hasTailorSnapshot() => _local.hasSynced(_userId, 'tailor');

  Future<List<ClothingOrder>> _remoteOrders() async {
    final rows = await _client
        .from('order_overview')
        .select()
        .order('created_at', ascending: false);
    return rows.map(ClothingOrder.fromJson).toList();
  }

  Future<List<ClothingOrder>> refreshCustomerOrders() async {
    final orders = await _remoteOrders();
    await _local.saveOrders(_userId, orders, removeMissing: true);
    await _local.markSynced(_userId, 'customer');
    return _local.loadOrders(_userId);
  }

  Future<List<ClothingOrder>> refreshTailorOrders() async {
    final orders = await _remoteOrders();
    final photos = <String, Uint8List>{};
    for (final order in orders) {
      for (final photoPath in order.imagePaths) {
        if (await _local.photoBytes(_userId, photoPath) != null) continue;
        photos[photoPath] = await _client.storage
            .from(_photoBucket)
            .download(photoPath);
      }
    }
    await _local.saveOrders(
      _userId,
      orders,
      photos: photos,
      markMissingRemoteDeleted: true,
    );
    final unarchived = orders
        .where((order) => order.tailorArchivedAt == null)
        .toList();
    if (unarchived.isNotEmpty) {
      final archivedAt = DateTime.now().toUtc();
      await _client
          .from('clothing_orders')
          .update({'tailor_archived_at': archivedAt.toIso8601String()})
          .inFilter('id', unarchived.map((order) => order.id).toList());
      await _local.saveOrders(
        _userId,
        unarchived
            .map((order) => order.copyWith(tailorArchivedAt: archivedAt))
            .toList(),
      );
    }
    await _local.markSynced(_userId, 'tailor');
    return _local.loadOrders(_userId);
  }

  Future<CustomerProfile> getOrCreateProfile() async {
    final userId = _userId;
    final rows = await _client
        .from('customer_profiles')
        .select()
        .eq('user_id', userId)
        .limit(1);
    if (rows.isNotEmpty) {
      final profile = CustomerProfile.fromJson(rows.first);
      await _local.saveProfile(profile);
      return profile;
    }
    final generatedName = 'عميل_${userId.substring(0, 12).toUpperCase()}';
    try {
      final row = await _client
          .from('customer_profiles')
          .insert({'user_id': userId, 'display_name': generatedName})
          .select()
          .single();
      final profile = CustomerProfile.fromJson(row);
      await _local.saveProfile(profile);
      return profile;
    } on PostgrestException catch (error) {
      if (error.code != '23505') rethrow;
      final row = await _client
          .from('customer_profiles')
          .select()
          .eq('user_id', userId)
          .single();
      final profile = CustomerProfile.fromJson(row);
      await _local.saveProfile(profile);
      return profile;
    }
  }

  Future<CustomerProfile> updateCustomerName(String name) async {
    final row = await _client
        .from('customer_profiles')
        .update({'display_name': name.trim()})
        .eq('user_id', _userId)
        .select()
        .single();
    final profile = CustomerProfile.fromJson(row);
    await _local.saveProfile(profile);
    return profile;
  }

  Future<ClothingOrder> addOrder(
    OrderInput input,
    CustomerProfile profile,
  ) async {
    final orderId = const Uuid().v4();
    final compressor = OrderPhotoCompressor();
    final prepared = <({String path, Uint8List bytes, String mimeType})>[];
    final items = <ClothingItem>[];
    for (final inputItem in input.items) {
      final itemId = const Uuid().v4();
      final imagePaths = <String>[];
      final photo = inputItem.photo;
      if (photo != null) {
        final compressed = await compressor.compress(
          await photo.readAsBytes(),
          photo.name,
        );
        final photoPath =
            '$_userId/$orderId/${const Uuid().v4()}.${compressed.extension}';
        prepared.add((
          path: photoPath,
          bytes: compressed.bytes,
          mimeType: compressed.mimeType,
        ));
        imagePaths.add(photoPath);
      }
      items.add(
        ClothingItem(
          id: itemId,
          name: inputItem.name,
          details: inputItem.details,
          imagePaths: imagePaths,
        ),
      );
    }
    final imagePaths = prepared.map((photo) => photo.path).toList();
    final summaryName = items.length == 1
        ? items.first.name
        : '${items.length} قطع';
    late final Map<String, dynamic> row;
    try {
      row = await _client
          .from('clothing_orders')
          .insert({
            'id': orderId,
            'customer_name': profile.displayName,
            'item_name': summaryName,
            'details': '',
            'items': items.map((item) => item.toJson()).toList(),
            'image_paths': imagePaths,
          })
          .select('id, status, created_at')
          .single();
    } on PostgrestException catch (error) {
      if (error.code == '23505') {
        throw const OrderLimitException(
          'عندك طلب مفتوح بالفعل. اقفله بعد الاستلام قبل ما تضيف طلب جديد.',
        );
      }
      rethrow;
    }
    final uploadedPaths = <String>[];
    try {
      for (final photo in prepared) {
        await _client.storage
            .from(_photoBucket)
            .uploadBinary(
              photo.path,
              photo.bytes,
              fileOptions: FileOptions(contentType: photo.mimeType),
            );
        uploadedPaths.add(photo.path);
      }
      final order = ClothingOrder(
        id: orderId,
        customerName: profile.displayName,
        customerNumber: profile.customerNumber,
        itemName: summaryName,
        details: '',
        status: row['status'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
        imagePaths: imagePaths,
        items: items,
      );
      await _local.saveOrders(
        _userId,
        [order],
        photos: {for (final photo in prepared) photo.path: photo.bytes},
      );
      return order;
    } catch (_) {
      if (uploadedPaths.isNotEmpty) {
        try {
          await _client.storage.from(_photoBucket).remove(uploadedPaths);
        } catch (_) {}
      }
      try {
        await _client.from('clothing_orders').delete().eq('id', orderId);
      } catch (_) {}
      rethrow;
    }
  }

  Future<Uint8List> photoBytes(ClothingOrder order, String photoPath) async {
    final cached = await _local.photoBytes(_userId, photoPath);
    if (cached != null) return cached;
    final bytes = await _client.storage.from(_photoBucket).download(photoPath);
    await _local.saveOrders(_userId, [order], photos: {photoPath: bytes});
    return bytes;
  }

  Future<int> registeredCustomerCount() async {
    final result = await _client.rpc('registered_customer_count');
    final count = (result as num).toInt();
    await _local.saveRegisteredCount(_userId, count);
    return count;
  }

  Future<List<CustomerProfile>> customerProfiles() async {
    final rows = await _client
        .from('customer_profiles')
        .select('user_id, customer_number, display_name')
        .order('customer_number');
    return rows.map(CustomerProfile.fromJson).toList();
  }

  Future<bool> isTailor() async {
    final rows = await _client
        .from('tailor_accounts')
        .select('user_id')
        .eq('user_id', _userId)
        .limit(1);
    return rows.isNotEmpty;
  }

  Future<ClothingOrder> updateStatus(ClothingOrder order, String status) async {
    await _client
        .from('clothing_orders')
        .update({'status': status})
        .eq('id', order.id);
    final updated = order.copyWith(status: status);
    await _local.saveOrders(_userId, [updated]);
    return updated;
  }

  Future<void> setItemCompleted(
    ClothingOrder order,
    ClothingItem item,
    bool completed,
  ) async {
    await _local.setItemCompleted(_userId, order.id, item.id, completed);
  }

  Future<void> deleteDeliveredOrder(ClothingOrder order) async {
    if (order.status != 'delivered' || order.tailorArchivedAt == null) {
      throw StateError('Order has not been delivered and archived.');
    }
    if (order.imagePaths.isNotEmpty) {
      await _client.storage.from(_photoBucket).remove(order.imagePaths);
    }
    await _client
        .from('clothing_orders')
        .delete()
        .eq('id', order.id)
        .select('id')
        .single();
    await _local.removeOrder(_userId, order.id);
  }

  Future<void> deleteLocalArchive(ClothingOrder order) =>
      _local.removeOrder(_userId, order.id);
}
