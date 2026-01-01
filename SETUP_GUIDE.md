# Quick Setup Guide

## 🚀 Getting Started

### Step 1: Install Dependencies
```bash
flutter pub get
```

### Step 2: Firebase Setup

1. **Create Firebase Project**
   - Go to https://console.firebase.google.com/
   - Create a new project
   - Enable Authentication (Phone)
   - Create Firestore database
   - Enable Cloud Messaging

2. **Android Configuration**
   - Add Android app in Firebase Console
   - Download `google-services.json`
   - Place in `android/app/`
   - Update `android/build.gradle`:
     ```gradle
     dependencies {
         classpath 'com.google.gms:google-services:4.4.0'
     }
     ```
   - Update `android/app/build.gradle`:
     ```gradle
     apply plugin: 'com.google.gms.google-services'
     ```

3. **iOS Configuration**
   - Add iOS app in Firebase Console
   - Download `GoogleService-Info.plist`
   - Place in `ios/Runner/`
   - Run `cd ios && pod install`

4. **Web Configuration**
   - Add Web app in Firebase Console
   - Copy config to `web/index.html`

### Step 3: Initialize Services Data

Create a script to initialize services in Firestore:

```dart
// lib/scripts/init_services.dart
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
  print('✅ Services initialized!');
}
```

Run: `dart lib/scripts/init_services.dart`

### Step 4: Razorpay Configuration

1. Sign up at https://razorpay.com/
2. Get your Key ID
3. Update `lib/presentation/screens/bookings/booking_screen.dart`:
   ```dart
   keyId: 'YOUR_RAZORPAY_KEY_ID',
   ```

### Step 5: Create Admin User

1. Register a user through the app
2. In Firestore, update the user document:
   ```json
   {
     "isAdmin": true
   }
   ```

### Step 6: Run the App

```bash
# Mobile
flutter run

# Web
flutter run -d chrome
```

## 🔧 Configuration Checklist

- [ ] Firebase project created
- [ ] `google-services.json` added (Android)
- [ ] `GoogleService-Info.plist` added (iOS)
- [ ] Firebase config added (Web)
- [ ] Services initialized in Firestore
- [ ] Razorpay Key ID configured
- [ ] Admin user created
- [ ] App tested on device/emulator

## 📱 Testing

### Test Authentication
1. Enter phone number
2. Verify OTP
3. Check user created in Firestore

### Test Booking Flow
1. Browse services
2. Select service
3. Choose date/time
4. Select location
4. Complete payment
5. Verify booking created

### Test Admin Dashboard
1. Login as admin
2. View bookings
3. Update booking status
4. Verify changes reflected

## 🐛 Troubleshooting

### Firebase Issues
- Ensure `google-services.json` is in correct location
- Check Firebase initialization in `main.dart`
- Verify Firestore rules allow read/write

### Payment Issues
- Verify Razorpay Key ID
- Check network connectivity
- Review payment logs

### Build Issues
- Run `flutter clean`
- Run `flutter pub get`
- Check Flutter version: `flutter --version`

## 📞 Need Help?

Refer to README.md for detailed documentation.

