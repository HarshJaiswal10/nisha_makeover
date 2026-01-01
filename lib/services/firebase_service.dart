import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../core/errors/failures.dart';
import 'fcm_handler.dart';

class FirebaseService {
  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;
  static FirebaseMessaging get messaging => FirebaseMessaging.instance;

  static Future<void> initialize() async {
    await Firebase.initializeApp();
    
    // Initialize FCM
    await FCMHandler.initialize();
    
    // Request notification permissions
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static Future<String?> getFCMToken() async {
    try {
      return await FCMHandler.getToken();
    } catch (e) {
      return null;
    }
  }

  static Future<void> initializeServices() async {
    // Initialize services data if not exists
    final servicesRef = firestore.collection('services');
    final snapshot = await servicesRef.limit(1).get();
    
    if (snapshot.docs.isEmpty) {
      // Services will be initialized by admin or through a separate script
      // This is just a placeholder
    }
  }
}

