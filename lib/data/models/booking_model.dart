import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nisha_makeover/domain/entities/booking_entity.dart';

class BookingModel extends BookingEntity {
  const BookingModel({
    required super.id,
    required super.userId,
    required super.serviceId,
    required super.serviceName,
    required super.bookingDate,
    required super.timeSlot,
    required super.serviceType,
    required super.location,
    required super.basePrice,
    super.homeServicePrice,
    super.travelExpense,
    super.couponDiscount,
    super.giftCardDiscount,
    required super.totalAmount,
    required super.paidAmount,
    required super.paymentStatus,
    required super.paymentMethod,
    super.paymentId,
    required super.status,
    super.couponCode,
    super.giftCardCode,
    super.notes,
    super.address,
    required super.createdAt,
    required super.updatedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      serviceId: json['serviceId'] as String,
      serviceName: json['serviceName'] as String,
      bookingDate: (json['bookingDate'] as Timestamp).toDate(),
      timeSlot: json['timeSlot'] as String,
      serviceType: json['serviceType'] as String,
      location: json['location'] as String,
      basePrice: (json['basePrice'] as num).toDouble(),
      homeServicePrice: (json['homeServicePrice'] as num?)?.toDouble() ?? 0,
      travelExpense: (json['travelExpense'] as num?)?.toDouble() ?? 0,
      couponDiscount: (json['couponDiscount'] as num?)?.toDouble() ?? 0,
      giftCardDiscount: (json['giftCardDiscount'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      paidAmount: (json['paidAmount'] as num).toDouble(),
      paymentStatus: json['paymentStatus'] as String,
      paymentMethod: json['paymentMethod'] as String,
      paymentId: json['paymentId'] as String?,
      status: json['status'] as String,
      couponCode: json['couponCode'] as String?,
      giftCardCode: json['giftCardCode'] as String?,
      notes: json['notes'] as String?,
      address: json['address'] as String?,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel.fromJson({
      ...data,
      'id': doc.id,
    });
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'timeSlot': timeSlot,
      'serviceType': serviceType,
      'location': location,
      'basePrice': basePrice,
      'homeServicePrice': homeServicePrice,
      'travelExpense': travelExpense,
      'couponDiscount': couponDiscount,
      'giftCardDiscount': giftCardDiscount,
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'paymentId': paymentId,
      'status': status,
      'couponCode': couponCode,
      'giftCardCode': giftCardCode,
      'notes': notes,
      'address': address,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  BookingEntity toEntity() {
    return BookingEntity(
      id: id,
      userId: userId,
      serviceId: serviceId,
      serviceName: serviceName,
      bookingDate: bookingDate,
      timeSlot: timeSlot,
      serviceType: serviceType,
      location: location,
      basePrice: basePrice,
      homeServicePrice: homeServicePrice,
      travelExpense: travelExpense,
      couponDiscount: couponDiscount,
      giftCardDiscount: giftCardDiscount,
      totalAmount: totalAmount,
      paidAmount: paidAmount,
      paymentStatus: paymentStatus,
      paymentMethod: paymentMethod,
      paymentId: paymentId,
      status: status,
      couponCode: couponCode,
      giftCardCode: giftCardCode,
      notes: notes,
      address: address,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

