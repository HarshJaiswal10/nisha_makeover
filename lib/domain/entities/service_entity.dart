import 'package:equatable/equatable.dart';

class ServiceEntity extends Equatable {
  final String id;
  final String category;
  final String subcategory;
  final String name;
  final String description;
  final double basePriceMin;
  final double basePriceMax;
  final HomeServicePricing? homeService;
  final String? imageUrl;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ServiceEntity({
    required this.id,
    required this.category,
    required this.subcategory,
    required this.name,
    required this.description,
    required this.basePriceMin,
    required this.basePriceMax,
    this.homeService,
    this.imageUrl,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        category,
        subcategory,
        name,
        description,
        basePriceMin,
        basePriceMax,
        homeService,
        imageUrl,
        isActive,
        createdAt,
        updatedAt,
      ];
}

class HomeServicePricing extends Equatable {
  final double ujjain;
  final double outsideUjjain;
  final bool travelExpenseRequired;

  const HomeServicePricing({
    required this.ujjain,
    required this.outsideUjjain,
    this.travelExpenseRequired = true,
  });

  @override
  List<Object?> get props => [ujjain, outsideUjjain, travelExpenseRequired];
}

