/// User Model
/// Represents a user in the system
class UserModel {
  final String id;
  final String name;
  final String? phoneNumber; // Optional - stored in Firestore only
  final double walletBalance;
  final String? profileImageUrl;
  final String role; // 'user' or 'admin'
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.name,
    this.phoneNumber, // Optional
    required this.walletBalance,
    this.profileImageUrl,
    this.role = 'user',
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert to Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber, // Can be null
      'walletBalance': walletBalance,
      'profileImageUrl': profileImageUrl,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from Firestore Map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'], // Can be null
      walletBalance: (map['walletBalance'] ?? 0.0).toDouble(),
      profileImageUrl: map['profileImageUrl'],
      role: map['role'] ?? 'user',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  // Copy with method
  UserModel copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    double? walletBalance,
    String? profileImageUrl,
    String? role,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      walletBalance: walletBalance ?? this.walletBalance,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
