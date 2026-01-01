import 'package:equatable/equatable.dart';

class GiftCardEntity extends Equatable {
  final String id;
  final String code;
  final double amount;
  final double remainingAmount;
  final String purchasedBy;
  final String? redeemedBy;
  final DateTime purchasedAt;
  final DateTime? redeemedAt;
  final DateTime? expiresAt;
  final bool isRedeemed;
  final bool isActive;

  const GiftCardEntity({
    required this.id,
    required this.code,
    required this.amount,
    required this.remainingAmount,
    required this.purchasedBy,
    this.redeemedBy,
    required this.purchasedAt,
    this.redeemedAt,
    this.expiresAt,
    this.isRedeemed = false,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [
        id,
        code,
        amount,
        remainingAmount,
        purchasedBy,
        redeemedBy,
        purchasedAt,
        redeemedAt,
        expiresAt,
        isRedeemed,
        isActive,
      ];
}

