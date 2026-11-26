class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String countryCode;
  final String phoneNumber;
  final bool isVerified;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.countryCode,
    required this.phoneNumber,
    this.isVerified = false,
  });

  String get formattedPhone => '$countryCode $phoneNumber';

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? countryCode,
    String? phoneNumber,
    bool? isVerified,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'countryCode': countryCode,
        'phoneNumber': phoneNumber,
        'isVerified': isVerified,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        countryCode: json['countryCode'] as String? ?? '+1',
        phoneNumber: json['phoneNumber'] as String? ?? '',
        isVerified: json['isVerified'] as bool? ?? false,
      );
}
