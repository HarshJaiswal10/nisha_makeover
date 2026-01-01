import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nisha_makeover/domain/entities/service_entity.dart';

class ServiceModel extends ServiceEntity {
  const ServiceModel({
    required super.id,
    required super.category,
    required super.subcategory,
    required super.name,
    required super.description,
    required super.basePriceMin,
    required super.basePriceMax,
    super.homeService,
    super.imageUrl,
    super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] as String,
      category: json['category'] as String,
      subcategory: json['subcategory'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      basePriceMin: (json['basePriceMin'] as num).toDouble(),
      basePriceMax: (json['basePriceMax'] as num).toDouble(),
      homeService: json['homeService'] != null
          ? HomeServicePricing(
              ujjain: (json['homeService']['ujjain'] as num).toDouble(),
              outsideUjjain:
                  (json['homeService']['outsideUjjain'] as num).toDouble(),
              travelExpenseRequired:
                  json['homeService']['travelExpenseRequired'] as bool? ?? true,
            )
          : null,
      imageUrl: json['imageUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }

  factory ServiceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ServiceModel.fromJson({
      ...data,
      'id': doc.id,
    });
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'subcategory': subcategory,
      'name': name,
      'description': description,
      'basePriceMin': basePriceMin,
      'basePriceMax': basePriceMax,
      'homeService': homeService != null
          ? {
              'ujjain': homeService!.ujjain,
              'outsideUjjain': homeService!.outsideUjjain,
              'travelExpenseRequired': homeService!.travelExpenseRequired,
            }
          : null,
      'imageUrl': imageUrl,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ServiceEntity toEntity() {
    return ServiceEntity(
      id: id,
      category: category,
      subcategory: subcategory,
      name: name,
      description: description,
      basePriceMin: basePriceMin,
      basePriceMax: basePriceMax,
      homeService: homeService,
      imageUrl: imageUrl,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

