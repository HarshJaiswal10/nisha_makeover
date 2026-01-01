class AppConstants {
  // App Info
  static const String appName = "Nisha's Makeup";
  static const String appVersion = "1.0.0";

  // Locations
  static const String locationUjjain = "Ujjain";
  static const String locationOutsideUjjain = "Outside Ujjain";

  // Service Types
  static const String serviceTypeSalon = "Salon";
  static const String serviceTypeHome = "Home Service";

  // Booking Status
  static const String bookingStatusPending = "Pending";
  static const String bookingStatusConfirmed = "Confirmed";
  static const String bookingStatusCompleted = "Completed";
  static const String bookingStatusCancelled = "Cancelled";

  // Categories
  static const String categoryHair = "Hair Styling & Treatment";
  static const String categoryNails = "Nail Art & Care";
  static const String categoryMakeup = "Makeup & Face Treatment";

  // Subcategories
  static const String subcategoryHaircuts = "Haircuts";
  static const String subcategoryHairColoring = "Hair Coloring";
  static const String subcategoryHairTreatments = "Hair Treatments";
  static const String subcategoryStyling = "Styling";
  static const String subcategoryManicures = "Manicures";
  static const String subcategoryPedicures = "Pedicures";
  static const String subcategoryNailArt = "Nail Art";
  static const String subcategoryMakeupApplication = "Makeup Application";
  static const String subcategoryEyebrowServices = "Eyebrow Services";
  static const String subcategoryLashServices = "Lash Services";
  static const String subcategoryPackages = "Combination Packages";

  // Time Slots (in 30-minute intervals)
  static const List<String> timeSlots = [
    "09:00 AM",
    "09:30 AM",
    "10:00 AM",
    "10:30 AM",
    "11:00 AM",
    "11:30 AM",
    "12:00 PM",
    "12:30 PM",
    "01:00 PM",
    "01:30 PM",
    "02:00 PM",
    "02:30 PM",
    "03:00 PM",
    "03:30 PM",
    "04:00 PM",
    "04:30 PM",
    "05:00 PM",
    "05:30 PM",
    "06:00 PM",
    "06:30 PM",
    "07:00 PM",
    "07:30 PM",
    "08:00 PM",
  ];

  // Notification Types
  static const String notificationBookingConfirmation = "booking_confirmation";
  static const String notificationBookingReminder = "booking_reminder";
  static const String notificationBookingCancellation = "booking_cancellation";
  static const String notificationStatusUpdate = "status_update";

  // Storage Keys
  static const String keyUserToken = "user_token";
  static const String keyUserId = "user_id";
  static const String keyUserPhone = "user_phone";
  static const String keyUserLanguage = "user_language";
  static const String keyOnboardingComplete = "onboarding_complete";

  // Payment
  static const String paymentMethodRazorpay = "razorpay";
  static const String paymentStatusSuccess = "success";
  static const String paymentStatusFailed = "failed";
  static const String paymentStatusPending = "pending";

  // Coupon Types
  static const String couponTypePercentage = "percentage";
  static const String couponTypeFlat = "flat";

  // Admin
  static const String adminEmail = "admin@nishamakeover.com";
  static const String adminCollection = "admins";

  // Collections
  static const String collectionUsers = "users";
  static const String collectionBookings = "bookings";
  static const String collectionServices = "services";
  static const String collectionCoupons = "coupons";
  static const String collectionGiftCards = "gift_cards";
  static const String collectionNotifications = "notifications";
  static const String collectionSettings = "settings";

  // Travel Expenses (Default - Admin can configure)
  static const double defaultTravelExpense = 500.0;

  // Booking Reminder (24 hours before)
  static const int bookingReminderHours = 24;
}

