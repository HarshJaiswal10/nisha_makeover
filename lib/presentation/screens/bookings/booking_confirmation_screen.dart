import 'package:flutter/material.dart';
import 'package:nisha_makeover/core/theme/app_theme.dart';
import 'package:nisha_makeover/services/booking_service.dart';
import 'package:nisha_makeover/data/models/booking_model.dart';
import 'package:nisha_makeover/core/utils/date_formatter.dart';
import 'package:nisha_makeover/core/utils/pricing_calculator.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final String bookingId;

  const BookingConfirmationScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      body: FutureBuilder<BookingModel?>(
        future: BookingService().getBookingById(bookingId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppTheme.errorRed,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading booking details',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          final booking = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Success Icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 60,
                    color: AppTheme.white,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Booking Confirmed!',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppTheme.successGreen,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your booking has been confirmed successfully',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                // Booking Details Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Booking Details',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 20),
                        _DetailRow(
                          label: 'Service',
                          value: booking.serviceName,
                        ),
                        const Divider(height: 24),
                        _DetailRow(
                          label: 'Date',
                          value: DateFormatter.formatBookingDate(booking.bookingDate),
                        ),
                        const Divider(height: 24),
                        _DetailRow(
                          label: 'Time',
                          value: booking.timeSlot,
                        ),
                        const Divider(height: 24),
                        _DetailRow(
                          label: 'Service Type',
                          value: booking.serviceType,
                        ),
                        const Divider(height: 24),
                        _DetailRow(
                          label: 'Location',
                          value: booking.location,
                        ),
                        if (booking.address != null) ...[
                          const Divider(height: 24),
                          _DetailRow(
                            label: 'Address',
                            value: booking.address!,
                          ),
                        ],
                        const Divider(height: 24),
                        _DetailRow(
                          label: 'Amount Paid',
                          value: PricingCalculator.formatPrice(booking.paidAmount),
                          isHighlight: true,
                        ),
                        const Divider(height: 24),
                        _DetailRow(
                          label: 'Booking ID',
                          value: booking.id.substring(0, 8).toUpperCase(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/home',
                      (route) => false,
                    );
                  },
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textLight,
                ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
                  color: isHighlight ? AppTheme.primaryPink : AppTheme.textDark,
                ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

