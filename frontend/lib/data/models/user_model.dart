import 'dart:convert';

class UserModel {
  final int id;
  final String firstName, lastName, email;
  final String? phone, profilePic, status;
  final DateTime? createdAt;
  final int orderCount;

  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.profilePic,
    this.status = 'active',
    this.createdAt,
    this.orderCount = 0,
  });

  String get fullName => '$firstName $lastName'.trim();
  bool get isActive   => status == 'active';
  bool get isBanned   => status == 'banned';

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: ((j['id'] ?? 0) as num).toInt(),
        firstName:  j['firstName']  as String? ?? '',
        lastName:   j['lastName']   as String? ?? '',
        email:      j['email']      as String? ?? '',
        phone:      j['phone']      as String?,
        profilePic: j['profilePic'] as String?,
        status:     j['status']     as String? ?? 'active',
        createdAt:  j['createdAt'] != null
            ? DateTime.tryParse(j['createdAt'].toString())
            : null,
        orderCount: (j['orderCount'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'status': status,
      };

  String toJsonString() => jsonEncode(toJson());
  static UserModel fromJsonString(String s) =>
      UserModel.fromJson(jsonDecode(s) as Map<String, dynamic>);

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? phone,
    String? profilePic,
    String? status,
  }) =>
      UserModel(
        id:         id,
        firstName:  firstName  ?? this.firstName,
        lastName:   lastName   ?? this.lastName,
        email:      email,
        phone:      phone      ?? this.phone,
        profilePic: profilePic ?? this.profilePic,
        status:     status     ?? this.status,
        createdAt:  createdAt,
        orderCount: orderCount,
      );
}