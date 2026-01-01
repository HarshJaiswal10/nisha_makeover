import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nisha_makeover/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.phoneNumber,
    super.name,
    super.email,
    super.address,
    super.profileImageUrl,
    super.isAdmin,
    super.language,
    required super.createdAt,
    required super.updatedAt,
    super.totalBookings,
    super.isNewClient,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      phoneNumber: json['phoneNumber'] as String,
      name: json['name'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
      isAdmin: json['isAdmin'] as bool? ?? false,
      language: json['language'] as String? ?? 'en',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
      totalBookings: json['totalBookings'] as int? ?? 0,
      isNewClient: json['isNewClient'] as bool? ?? true,
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel.fromJson({
      ...data,
      'id': doc.id,
    });
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'name': name,
      'email': email,
      'address': address,
      'profileImageUrl': profileImageUrl,
      'isAdmin': isAdmin,
      'language': language,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'totalBookings': totalBookings,
      'isNewClient': isNewClient,
    };
  }

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      phoneNumber: phoneNumber,
      name: name,
      email: email,
      address: address,
      profileImageUrl: profileImageUrl,
      isAdmin: isAdmin,
      language: language,
      createdAt: createdAt,
      updatedAt: updatedAt,
      totalBookings: totalBookings,
      isNewClient: isNewClient,
    );
  }
}

