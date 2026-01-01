import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/failures.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseService.messaging;
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  // Initialize notifications
  Future<void> initialize() async {
    // Request permission
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpened);
  }

  void _handleForegroundMessage(RemoteMessage message) {
    // Handle foreground notification
    // You can show a local notification here
  }

  void _handleMessageOpened(RemoteMessage message) {
    // Handle when user taps on notification
  }

  // Send notification to user
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
    Map<String, dynamic>? data,
  }) async {
    try {
      // Get user's FCM token
      final userDoc = await _firestore
          .collection(AppConstants.collectionUsers)
          .doc(userId)
          .get();

      if (!userDoc.exists) return;

      final fcmToken = userDoc.data()?['fcmToken'] as String?;
      if (fcmToken == null) return;

      // Save notification to database
      await _firestore.collection(AppConstants.collectionNotifications).add({
        'userId': userId,
        'title': title,
        'body': body,
        'type': type,
        'data': data ?? {},
        'read': false,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      });

      // In a real app, you would send the notification via Cloud Functions
      // or a backend service. For now, we'll just save it to the database.
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Send booking confirmation notification
  Future<void> sendBookingConfirmation({
    required String userId,
    required String bookingId,
    required String serviceName,
    required DateTime bookingDate,
  }) async {
    await sendNotification(
      userId: userId,
      title: 'Booking Confirmed!',
      body: 'Your booking for $serviceName on ${bookingDate.toString().split(' ')[0]} has been confirmed.',
      type: AppConstants.notificationBookingConfirmation,
      data: {
        'bookingId': bookingId,
      },
    );
  }

  // Send booking reminder
  Future<void> sendBookingReminder({
    required String userId,
    required String bookingId,
    required String serviceName,
    required DateTime bookingDate,
  }) async {
    await sendNotification(
      userId: userId,
      title: 'Booking Reminder',
      body: 'You have a booking for $serviceName tomorrow at ${bookingDate.toString().split(' ')[0]}.',
      type: AppConstants.notificationBookingReminder,
      data: {
        'bookingId': bookingId,
      },
    );
  }

  // Send status update notification
  Future<void> sendStatusUpdate({
    required String userId,
    required String bookingId,
    required String status,
  }) async {
    await sendNotification(
      userId: userId,
      title: 'Booking Status Updated',
      body: 'Your booking status has been updated to $status.',
      type: AppConstants.notificationStatusUpdate,
      data: {
        'bookingId': bookingId,
        'status': status,
      },
    );
  }

  // Get user notifications
  Future<List<Map<String, dynamic>>> getUserNotifications(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.collectionNotifications)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>,
      }).toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    await _firestore
        .collection(AppConstants.collectionNotifications)
        .doc(notificationId)
        .update({'read': true});
  }
}

