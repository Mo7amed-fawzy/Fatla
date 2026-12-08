class ClothingItem {
  const ClothingItem({
    required this.id,
    required this.name,
    required this.details,
    this.imagePaths = const [],
  });

  final String id;
  final String name;
  final String details;
  final List<String> imagePaths;

  factory ClothingItem.fromJson(Map<String, dynamic> json) => ClothingItem(
    id: json['id'] as String,
    name: json['name'] as String,
    details: json['details'] as String? ?? '',
    imagePaths:
        (json['image_paths'] as List<dynamic>?)
            ?.map((path) => path as String)
            .toList() ??
        const [],
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'details': details,
    'image_paths': imagePaths,
  };
}
