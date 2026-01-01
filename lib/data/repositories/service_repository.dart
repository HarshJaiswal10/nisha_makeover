import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service_model.dart';
import 'package:nisha_makeover/domain/entities/service_entity.dart';
import 'package:nisha_makeover/core/constants/app_constants.dart';
import 'package:nisha_makeover/services/firebase_service.dart';
import 'package:nisha_makeover/core/errors/failures.dart';

class ServiceRepository {
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  // Get all services
  Future<List<ServiceEntity>> getAllServices() async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.collectionServices)
          .where('isActive', isEqualTo: true)
          .orderBy('category')
          .orderBy('subcategory')
          .get();

      return snapshot.docs
          .map((doc) => ServiceModel.fromFirestore(doc).toEntity())
          .toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Get services by category
  Future<List<ServiceEntity>> getServicesByCategory(String category) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.collectionServices)
          .where('category', isEqualTo: category)
          .where('isActive', isEqualTo: true)
          .orderBy('subcategory')
          .get();

      return snapshot.docs
          .map((doc) => ServiceModel.fromFirestore(doc).toEntity())
          .toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Get service by ID
  Future<ServiceEntity?> getServiceById(String serviceId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.collectionServices)
          .doc(serviceId)
          .get();

      if (!doc.exists) return null;

      return ServiceModel.fromFirestore(doc).toEntity();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Get services by subcategory
  Future<List<ServiceEntity>> getServicesBySubcategory(
    String category,
    String subcategory,
  ) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.collectionServices)
          .where('category', isEqualTo: category)
          .where('subcategory', isEqualTo: subcategory)
          .where('isActive', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => ServiceModel.fromFirestore(doc).toEntity())
          .toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  // Initialize services (for admin)
  Future<void> initializeServices(List<Map<String, dynamic>> services) async {
    try {
      final batch = _firestore.batch();

      for (final serviceData in services) {
        final docRef = _firestore
            .collection(AppConstants.collectionServices)
            .doc(serviceData['id'] as String);
        batch.set(docRef, serviceData);
      }

      await batch.commit();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}

