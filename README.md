# Nisha's Makeup - Flutter Booking App

A production-ready Flutter application for a single makeup artist business with mobile (Android & iOS) and web (PWA) support, including an admin dashboard.

## 🎨 Features

### User Features
- **OTP-based Authentication** - Secure phone number verification
- **Service Catalog** - Browse services by category (Hair, Nails, Makeup)
- **Location-based Pricing** - Dynamic pricing for Ujjain and Outside Ujjain
- **Home Service & Salon** - Choose between home service or salon booking
- **Booking Management** - View booking history and status
- **Payment Integration** - Razorpay payment gateway
- **Push Notifications** - Booking confirmations and reminders
- **Multi-language Support** - English and Hindi

### Admin Features
- **Admin Dashboard** - Manage all bookings
- **Booking Status Management** - Update booking status (Pending, Confirmed, Completed, Cancelled)
- **Client Management** - View new and returning clients
- **Service Management** - Configure services and pricing
- **Analytics** - View booking statistics

## 🏗️ Architecture

The app follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/              # Core utilities, theme, constants
├── data/              # Data layer (models, repositories, data sources)
├── domain/             # Domain layer (entities, use cases)
├── presentation/       # UI layer (screens, widgets, BLoC)
└── services/          # External services (Firebase, Payment, etc.)
```

## 📋 Prerequisites

- Flutter SDK (3.5.0 or higher)
- Dart SDK
- Firebase account
- Razorpay account
- Android Studio / Xcode (for mobile development)

## 🚀 Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd nisha_makeover
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Setup

#### 3.1 Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable Authentication (Phone)
4. Create Firestore database
5. Enable Cloud Messaging

#### 3.2 Android Setup
1. In Firebase Console, add Android app
2. Download `google-services.json`
3. Place it in `android/app/`
4. Update `android/build.gradle`:
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.4.0'
   }
   ```
5. Update `android/app/build.gradle`:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

#### 3.3 iOS Setup
1. In Firebase Console, add iOS app
2. Download `GoogleService-Info.plist`
3. Place it in `ios/Runner/`
4. Update `ios/Podfile`:
   ```ruby
   pod 'Firebase/Auth'
   pod 'Firebase/Firestore'
   pod 'Firebase/Messaging'
   ```

#### 3.4 Web Setup
1. In Firebase Console, add Web app
2. Copy Firebase config
3. Create `lib/core/config/firebase_config.dart`:
   ```dart
   class FirebaseConfig {
     static const String apiKey = "YOUR_API_KEY";
     static const String authDomain = "YOUR_AUTH_DOMAIN";
     static const String projectId = "YOUR_PROJECT_ID";
     static const String storageBucket = "YOUR_STORAGE_BUCKET";
     static const String messagingSenderId = "YOUR_SENDER_ID";
     static const String appId = "YOUR_APP_ID";
   }
   ```

### 4. Razorpay Setup

1. Sign up at [Razorpay](https://razorpay.com/)
2. Get your Key ID and Key Secret
3. Update `lib/presentation/screens/bookings/booking_screen.dart`:
   ```dart
   keyId: 'YOUR_RAZORPAY_KEY_ID',
   ```

### 5. Initialize Services Data

Run the following script to initialize services in Firestore:

```dart
// Create a script: lib/scripts/initialize_services.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../data/services/services_data.dart';

Future<void> main() async {
  await Firebase.initializeApp();
  final services = ServicesData.getInitialServices();
  final firestore = FirebaseFirestore.instance;
  
  final batch = firestore.batch();
  for (final service in services) {
    final docRef = firestore.collection('services').doc(service['id'] as String);
    batch.set(docRef, service);
  }
  await batch.commit();
  print('Services initialized!');
}
```

### 6. Run the App

```bash
# Mobile
flutter run

# Web
flutter run -d chrome

# Build for production
flutter build apk --release  # Android
flutter build ios --release   # iOS
flutter build web --release   # Web
```

## 📱 Platform-Specific Setup

### Android

1. Update `android/app/build.gradle`:
   ```gradle
   minSdkVersion 21
   targetSdkVersion 34
   ```

2. Add permissions in `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
   ```

### iOS

1. Update `ios/Podfile`:
   ```ruby
   platform :ios, '12.0'
   ```

2. Enable capabilities in Xcode:
   - Push Notifications
   - Background Modes

### Web

1. Update `web/index.html` with Firebase config
2. Enable PWA features in `web/manifest.json`

## 🗄️ Database Schema

### Collections

#### users
```json
{
  "id": "string",
  "phoneNumber": "string",
  "name": "string?",
  "email": "string?",
  "address": "string?",
  "isAdmin": "boolean",
  "language": "string",
  "totalBookings": "number",
  "isNewClient": "boolean",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

#### bookings
```json
{
  "id": "string",
  "userId": "string",
  "serviceId": "string",
  "serviceName": "string",
  "bookingDate": "timestamp",
  "timeSlot": "string",
  "serviceType": "string",
  "location": "string",
  "basePrice": "number",
  "homeServicePrice": "number",
  "travelExpense": "number",
  "totalAmount": "number",
  "paidAmount": "number",
  "paymentStatus": "string",
  "status": "string",
  "address": "string?",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

#### services
```json
{
  "id": "string",
  "category": "string",
  "subcategory": "string",
  "name": "string",
  "description": "string",
  "basePriceMin": "number",
  "basePriceMax": "number",
  "homeService": {
    "ujjain": "number",
    "outsideUjjain": "number",
    "travelExpenseRequired": "boolean"
  },
  "isActive": "boolean",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

## 🎨 Theme

The app uses a **Baby Pink & White** color scheme:
- Primary Pink: `#FFB6C1`
- Accent Pink: `#FF69B4`
- White: `#FFFFFF`
- Off White: `#FAFAFA`

## 📦 Key Dependencies

- `firebase_core` - Firebase initialization
- `firebase_auth` - Authentication
- `cloud_firestore` - Database
- `firebase_messaging` - Push notifications
- `razorpay_flutter` - Payment gateway
- `flutter_bloc` - State management
- `google_fonts` - Typography
- `table_calendar` - Date picker
- `pin_code_fields` - OTP input

## 🔐 Security Notes

1. **Never commit** Firebase config files or API keys
2. Use environment variables for sensitive data
3. Enable Firestore security rules
4. Implement proper authentication checks

## 📝 Admin Setup

To create an admin user:

1. Register a user through the app
2. In Firestore, update the user document:
   ```json
   {
     "isAdmin": true
   }
   ```

## 🚢 Deployment

### Android (Play Store)
1. Generate signed APK/AAB
2. Create Play Store listing
3. Upload APK/AAB
4. Submit for review

### iOS (App Store)
1. Configure signing in Xcode
2. Archive the build
3. Upload to App Store Connect
4. Submit for review

### Web (Hosting)
1. Build web app: `flutter build web`
2. Deploy to Firebase Hosting, Netlify, or Vercel
3. Configure custom domain (optional)

## 🐛 Troubleshooting

### Common Issues

1. **Firebase not initialized**
   - Ensure `google-services.json` is in the correct location
   - Check Firebase initialization in `main.dart`

2. **Payment not working**
   - Verify Razorpay Key ID
   - Check network connectivity
   - Ensure proper error handling

3. **Notifications not received**
   - Check FCM token registration
   - Verify notification permissions
   - Check Firebase Cloud Messaging setup

## 📄 License

This project is proprietary software for Nisha's Makeup business.

## 👥 Support

For issues or questions, please contact the development team.

---

**Built with ❤️ using Flutter**
