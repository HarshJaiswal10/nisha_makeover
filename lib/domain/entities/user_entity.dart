import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String phoneNumber;
  final String? name;
  final String? email;
  final String? address;
  final String? profileImageUrl;
  final bool isAdmin;
  final String language; // en, hi
  final DateTime createdAt;
  final DateTime updatedAt;
  final int totalBookings;
  final bool isNewClient;

  const UserEntity({
    required this.id,
    required this.phoneNumber,
    this.name,
    this.email,
    this.address,
    this.profileImageUrl,
    this.isAdmin = false,
    this.language = 'en',
    required this.createdAt,
    required this.updatedAt,
    this.totalBookings = 0,
    this.isNewClient = true,
  });

  @override
  List<Object?> get props => [
        id,
        phoneNumber,
        name,
        email,
        address,
        profileImageUrl,
        isAdmin,
        language,
        createdAt,
        updatedAt,
        totalBookings,
        isNewClient,
      ];
}

