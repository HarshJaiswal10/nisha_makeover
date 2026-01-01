import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import '../core/errors/failures.dart';
import '../data/models/user_model.dart';
import '../services/firebase_service.dart';
import '../core/constants/app_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseService.auth;
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  // Send OTP
  Future<String> sendOTP(String phoneNumber) async {
    final completer = Completer<String>();

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) {
        completer.completeError(
          AuthFailure(e.message ?? 'OTP verification failed'),
        );
      },
      codeSent: (verificationId, resendToken) {
        completer.complete(verificationId);
      },
      codeAutoRetrievalTimeout: (verificationId) {},
    );

    return completer.future;
  }

  // Verify OTP
  Future<UserModel> verifyOTP(String verificationId, String smsCode) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        throw const AuthFailure('User not found');
      }

      // Get or create user document
      final userDoc = await _firestore
          .collection(AppConstants.collectionUsers)
          .doc(user.uid)
          .get();

      UserModel userModel;

      if (userDoc.exists) {
        userModel = UserModel.fromFirestore(userDoc);
      } else {
        // Create new user
        final newUser = UserModel(
          id: user.uid,
          phoneNumber: user.phoneNumber ?? '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isNewClient: true,
        );

        await _firestore
            .collection(AppConstants.collectionUsers)
            .doc(user.uid)
            .set(newUser.toJson());

        userModel = newUser;
      }

      // Save FCM token
      final fcmToken = await FirebaseService.getFCMToken();
      if (fcmToken != null) {
        await _firestore
            .collection(AppConstants.collectionUsers)
            .doc(user.uid)
            .update({'fcmToken': fcmToken});
      }

      return userModel;
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  // Get current user
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final userDoc = await _firestore
          .collection(AppConstants.collectionUsers)
          .doc(user.uid)
          .get();

      if (!userDoc.exists) return null;

      return UserModel.fromFirestore(userDoc);
    } catch (e) {
      return null;
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String userId,
    String? name,
    String? email,
    String? address,
    String? profileImageUrl,
  }) async {
    try {
      await _firestore
          .collection(AppConstants.collectionUsers)
          .doc(userId)
          .update({
        if (name != null) 'name': name,
        if (email != null) 'email': email,
        if (address != null) 'address': address,
        if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Check if user is admin
  Future<bool> isAdmin(String userId) async {
    try {
      final userDoc = await _firestore
          .collection(AppConstants.collectionUsers)
          .doc(userId)
          .get();

      if (!userDoc.exists) return false;

      final user = UserModel.fromFirestore(userDoc);
      return user.isAdmin;
    } catch (e) {
      return false;
    }
  }
}
