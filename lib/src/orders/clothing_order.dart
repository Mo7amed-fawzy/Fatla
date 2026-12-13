import 'clothing_item.dart';

class ClothingOrder {
  const ClothingOrder({
    required this.id,
    required this.customerName,
    required this.customerNumber,
    required this.itemName,
    required this.details,
    required this.status,
    required this.createdAt,
    this.imagePaths = const [],
    this.items = const [],
    this.completedItemIds = const {},
    this.tailorArchivedAt,
    this.isRemoteDeleted = false,
  });

  final String id;
  final String customerName;
  final int? customerNumber;
  final String itemName;
  final String details;
  final String status;
  final DateTime createdAt;
  final List<String> imagePaths;
  final List<ClothingItem> items;
  final Set<String> completedItemIds;
  final DateTime? tailorArchivedAt;
  final bool isRemoteDeleted;

  List<ClothingItem> get displayItems => items.isNotEmpty
      ? items
      : [
          ClothingItem(
            id: id,
            name: itemName,
            details: details,
            imagePaths: imagePaths,
          ),
        ];

  ClothingOrder copyWith({
    String? status,
    DateTime? tailorArchivedAt,
    Set<String>? completedItemIds,
  }) => ClothingOrder(
    id: id,
    customerName: customerName,
    customerNumber: customerNumber,
    itemName: itemName,
    details: details,
    status: status ?? this.status,
    createdAt: createdAt,
    imagePaths: imagePaths,
    items: items,
    completedItemIds: completedItemIds ?? this.completedItemIds,
    tailorArchivedAt: tailorArchivedAt ?? this.tailorArchivedAt,
    isRemoteDeleted: isRemoteDeleted,
  );

  factory ClothingOrder.fromJson(Map<String, dynamic> json) => ClothingOrder(
    id: json['id'] as String,
    customerName: json['customer_name'] as String,
    customerNumber: (json['customer_number'] as num?)?.toInt(),
    itemName: json['item_name'] as String,
    details: json['details'] as String,
    status: json['status'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    imagePaths:
        (json['image_paths'] as List<dynamic>?)
            ?.map((path) => path as String)
            .toList() ??
        const [],
    items:
        (json['items'] as List<dynamic>?)
            ?.map((item) => ClothingItem.fromJson(item as Map<String, dynamic>))
            .toList() ??
        const [],
    tailorArchivedAt: json['tailor_archived_at'] == null
        ? null
        : DateTime.parse(json['tailor_archived_at'] as String),
  );
}
