import 'package:flutter/material.dart';
import 'package:nisha_makeover/services/auth_service.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../home/home_screen.dart';
import 'package:nisha_makeover/core/constants/app_strings.dart';
import 'package:nisha_makeover/core/theme/app_theme.dart';


class OTPVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final String verificationId;

  const OTPVerificationScreen({
    super.key,
    required this.phoneNumber,
    required this.verificationId,
  });

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  final _otpController = TextEditingController();
  bool _isLoading = false;
  String? _verificationId;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOTP() async {
  if (_otpController.text.length != 6) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please enter a valid 6-digit OTP'),
        backgroundColor: AppTheme.errorRed,
      ),
    );
    return;
  }

  setState(() => _isLoading = true);

  try {
    final authService = AuthService();

    final user = await authService.verifyOTP(
      widget.verificationId, // ✅ ONLY THIS
      _otpController.text,
    );

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString()),
        backgroundColor: AppTheme.errorRed,
      ),
    );
  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text(AppStrings.otpVerification),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              Text(
                'Enter OTP',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.textDark,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'We sent a verification code to\n${widget.phoneNumber}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textLight,
                    ),
              ),
              const SizedBox(height: 48),
              PinCodeTextField(
                appContext: context,
                length: 6,
                controller: _otpController,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(12),
                  fieldHeight: 60,
                  fieldWidth: 50,
                  activeFillColor: AppTheme.white,
                  inactiveFillColor: AppTheme.white,
                  selectedFillColor: AppTheme.white,
                  activeColor: AppTheme.primaryPink,
                  inactiveColor: AppTheme.dividerGrey,
                  selectedColor: AppTheme.primaryPink,
                ),
                keyboardType: TextInputType.number,
                enableActiveFill: true,
                onCompleted: (value) => _verifyOTP(),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _verifyOTP,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppTheme.white),
                        ),
                      )
                    : const Text(AppStrings.verify),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () async {
                        try {
                          final authService = AuthService();
                          final newVerificationId =
                              await authService.sendOTP(widget.phoneNumber);

                          if (!mounted) return;

                          setState(() {
                            // overwrite the old verificationId
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OTPVerificationScreen(
                                  phoneNumber: widget.phoneNumber,
                                  verificationId: newVerificationId,
                                ),
                              ),
                            );
                          });
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.toString())),
                          );
                        }
                      },
                child: const Text(AppStrings.resendOtp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

