import 'package:nisha_makeover/domain/entities/service_entity.dart';
import '../constants/app_constants.dart';

class PricingCalculator {
  /// Calculate the final price based on service, location, and service type
  static double calculatePrice({
    required ServiceEntity service,
    required String serviceType, // Salon or Home Service
    required String location, // Ujjain or Outside Ujjain
    double travelExpense = AppConstants.defaultTravelExpense,
  }) {
    if (serviceType == AppConstants.serviceTypeSalon) {
      // For salon service, return the base price (average of min and max)
      return (service.basePriceMin + service.basePriceMax) / 2;
    } else {
      // For home service
      if (service.homeService == null) {
        // If no home service pricing, use base price
        return (service.basePriceMin + service.basePriceMax) / 2;
      }

      double homeServicePrice = location == AppConstants.locationUjjain
          ? service.homeService!.ujjain
          : service.homeService!.outsideUjjain;

      // Add travel expense if required and location is outside Ujjain
      if (service.homeService!.travelExpenseRequired &&
          location == AppConstants.locationOutsideUjjain) {
        return homeServicePrice + travelExpense;
      }

      return homeServicePrice;
    }
  }

  /// Get price breakdown for display
  static Map<String, double> getPriceBreakdown({
    required ServiceEntity service,
    required String serviceType,
    required String location,
    double travelExpense = AppConstants.defaultTravelExpense,
    double couponDiscount = 0,
    double giftCardDiscount = 0,
  }) {
    double basePrice = (service.basePriceMin + service.basePriceMax) / 2;
    double homeServicePrice = 0;
    double travelExpenseAmount = 0;
    double subtotal = 0;

    if (serviceType == AppConstants.serviceTypeHome) {
      if (service.homeService != null) {
        homeServicePrice = location == AppConstants.locationUjjain
            ? service.homeService!.ujjain
            : service.homeService!.outsideUjjain;

        if (service.homeService!.travelExpenseRequired &&
            location == AppConstants.locationOutsideUjjain) {
          travelExpenseAmount = travelExpense;
        }
      } else {
        homeServicePrice = basePrice;
      }
      subtotal = homeServicePrice + travelExpenseAmount;
    } else {
      subtotal = basePrice;
    }

    double total = subtotal - couponDiscount - giftCardDiscount;

    return {
      'basePrice': basePrice,
      'homeServicePrice': homeServicePrice,
      'travelExpense': travelExpenseAmount,
      'subtotal': subtotal,
      'couponDiscount': couponDiscount,
      'giftCardDiscount': giftCardDiscount,
      'total': total > 0 ? total : 0,
    };
  }

  /// Format price to currency string
  static String formatPrice(double price) {
    return '₹${price.toStringAsFixed(0)}';
  }

  /// Format price range
  static String formatPriceRange(double min, double max) {
    return '₹${min.toStringAsFixed(0)} – ₹${max.toStringAsFixed(0)}';
  }
}

