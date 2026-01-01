import 'package:equatable/equatable.dart';

class BookingEntity extends Equatable {
  final String id;
  final String userId;
  final String serviceId;
  final String serviceName;
  final DateTime bookingDate;
  final String timeSlot;
  final String serviceType; // Salon or Home Service
  final String location; // Ujjain or Outside Ujjain
  final double basePrice;
  final double homeServicePrice;
  final double travelExpense;
  final double couponDiscount;
  final double giftCardDiscount;
  final double totalAmount;
  final double paidAmount;
  final String paymentStatus;
  final String paymentMethod;
  final String? paymentId;
  final String status; // Pending, Confirmed, Completed, Cancelled
  final String? couponCode;
  final String? giftCardCode;
  final String? notes;
  final String? address; // For home service
  final DateTime createdAt;
  final DateTime updatedAt;

  const BookingEntity({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.serviceName,
    required this.bookingDate,
    required this.timeSlot,
    required this.serviceType,
    required this.location,
    required this.basePrice,
    this.homeServicePrice = 0,
    this.travelExpense = 0,
    this.couponDiscount = 0,
    this.giftCardDiscount = 0,
    required this.totalAmount,
    required this.paidAmount,
    required this.paymentStatus,
    required this.paymentMethod,
    this.paymentId,
    required this.status,
    this.couponCode,
    this.giftCardCode,
    this.notes,
    this.address,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        serviceId,
        serviceName,
        bookingDate,
        timeSlot,
        serviceType,
        location,
        basePrice,
        homeServicePrice,
        travelExpense,
        couponDiscount,
        giftCardDiscount,
        totalAmount,
        paidAmount,
        paymentStatus,
        paymentMethod,
        paymentId,
        status,
        couponCode,
        giftCardCode,
        notes,
        address,
        createdAt,
        updatedAt,
      ];
}

