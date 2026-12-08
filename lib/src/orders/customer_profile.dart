class CustomerProfile {
  const CustomerProfile({
    required this.userId,
    required this.customerNumber,
    required this.displayName,
  });

  final String userId;
  final int customerNumber;
  final String displayName;

  factory CustomerProfile.fromJson(Map<String, dynamic> json) =>
      CustomerProfile(
        userId: json['user_id'] as String,
        customerNumber: (json['customer_number'] as num).toInt(),
        displayName: json['display_name'] as String,
      );
}
