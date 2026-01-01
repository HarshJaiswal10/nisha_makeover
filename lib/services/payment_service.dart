import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../core/errors/failures.dart';

class PaymentService {
  late Razorpay _razorpay;
  Function(PaymentSuccessResponse)? onSuccess;
  Function(PaymentFailureResponse)? onFailure;

  void initialize({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onFailure,
  }) {
    this.onSuccess = onSuccess;
    this.onFailure = onFailure;

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    if (onSuccess != null) {
      onSuccess!(response);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (onFailure != null) {
      onFailure!(response);
    }
  }

  Future<void> openCheckout({
    required String keyId,
    required double amount,
    required String name,
    required String description,
    required String prefillContact,
    required String prefillEmail,
    Map<String, dynamic>? notes,
  }) async {
    try {
      final options = {
        'key': keyId,
        'amount': (amount * 100).toInt(), // Amount in paise
        'name': name,
        'description': description,
        'prefill': {
          'contact': prefillContact,
          'email': prefillEmail,
        },
        'external': {
          'wallets': ['paytm']
        },
        if (notes != null) 'notes': notes,
      };

      _razorpay.open(options);
    } catch (e) {
      throw PaymentFailure(e.toString());
    }
  }

  void dispose() {
    _razorpay.clear();
  }
}

