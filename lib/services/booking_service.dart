import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/models/booking_model.dart';
import '../domain/entities/booking_entity.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/failures.dart';
import '../services/firebase_service.dart';
import 'package:uuid/uuid.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseService.firestore;
  final _uuid = const Uuid();

  // Create booking
  Future<BookingModel> createBooking({
    required String userId,
    required String serviceId,
    required String serviceName,
    required DateTime bookingDate,
    required String timeSlot,
    required String serviceType,
    required String location,
    required double basePrice,
    required double totalAmount,
    required double paidAmount,
    required String paymentStatus,
    required String paymentMethod,
    String? paymentId,
    String? couponCode,
    String? giftCardCode,
    String? notes,
    String? address,
    double homeServicePrice = 0,
    double travelExpense = 0,
    double couponDiscount = 0,
    double giftCardDiscount = 0,
  }) async {
    try {
      final bookingId = _uuid.v4();
      final now = DateTime.now();

      final booking = BookingModel(
        id: bookingId,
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
        status: AppConstants.bookingStatusPending,
        couponCode: couponCode,
        giftCardCode: giftCardCode,
        notes: notes,
        address: address,
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection(AppConstants.collectionBookings)
          .doc(bookingId)
          .set(booking.toJson());

      // Update user's booking count
      await _firestore
          .collection(AppConstants.collectionUsers)
          .doc(userId)
          .update({
        'totalBookings': FieldValue.increment(1),
        'isNewClient': false,
        'updatedAt': Timestamp.fromDate(now),
      });

      return booking;
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Get user bookings
  Future<List<BookingModel>> getUserBookings(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.collectionBookings)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Get all bookings (for admin)
  Future<List<BookingModel>> getAllBookings({
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query query = _firestore
          .collection(AppConstants.collectionBookings)
          .orderBy('createdAt', descending: true);

      if (status != null) {
        query = query.where('status', isEqualTo: status);
      }

      if (startDate != null) {
        query = query.where('bookingDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }

      if (endDate != null) {
        query = query.where('bookingDate',
            isLessThanOrEqualTo: Timestamp.fromDate(endDate));
      }

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Get booking by ID
  Future<BookingModel?> getBookingById(String bookingId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.collectionBookings)
          .doc(bookingId)
          .get();

      if (!doc.exists) return null;

      return BookingModel.fromFirestore(doc);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Update booking status
  Future<void> updateBookingStatus(
    String bookingId,
    String status,
  ) async {
    try {
      await _firestore
          .collection(AppConstants.collectionBookings)
          .doc(bookingId)
          .update({
        'status': status,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Update payment status
  Future<void> updatePaymentStatus(
    String bookingId,
    String paymentStatus,
    String? paymentId,
  ) async {
    try {
      await _firestore
          .collection(AppConstants.collectionBookings)
          .doc(bookingId)
          .update({
        'paymentStatus': paymentStatus,
        if (paymentId != null) 'paymentId': paymentId,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Cancel booking
  Future<void> cancelBooking(String bookingId, String? reason) async {
    try {
      await _firestore
          .collection(AppConstants.collectionBookings)
          .doc(bookingId)
          .update({
        'status': AppConstants.bookingStatusCancelled,
        'notes': reason,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}

