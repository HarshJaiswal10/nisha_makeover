import 'package:equatable/equatable.dart';

class CouponEntity extends Equatable {
  final String id;
  final String code;
  final String type; // percentage or flat
  final double value;
  final double? minOrderValue;
  final double? maxDiscount;
  final DateTime validFrom;
  final DateTime validUntil;
  final int? usageLimit;
  final int usedCount;
  final bool isActive;
  final DateTime createdAt;

  const CouponEntity({
    required this.id,
    required this.code,
    required this.type,
    required this.value,
    this.minOrderValue,
    this.maxDiscount,
    required this.validFrom,
    required this.validUntil,
    this.usageLimit,
    this.usedCount = 0,
    this.isActive = true,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        code,
        type,
        value,
        minOrderValue,
        maxDiscount,
        validFrom,
        validUntil,
        usageLimit,
        usedCount,
        isActive,
        createdAt,
      ];
}

