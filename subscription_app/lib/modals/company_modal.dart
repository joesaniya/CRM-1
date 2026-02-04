class Company {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String subscriptionPlan;
  final DateTime createdAt;
  final bool isActive;

  Company({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.subscriptionPlan,
    required this.createdAt,
    required this.isActive,
  });

  /// Convert Firestore document → Company object
  factory Company.fromMap(Map<String, dynamic> map, String documentId) {
    return Company(
      id: documentId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      subscriptionPlan: map['subscriptionPlan'] ?? 'free',
      createdAt: DateTime.parse(map['createdAt']),
      isActive: map['isActive'] ?? true,
    );
  }

  /// Convert Company object → Firestore document
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'subscriptionPlan': subscriptionPlan,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }
}
