import 'package:flutter/material.dart';
import 'package:nisha_makeover/core/theme/app_theme.dart';
import 'package:nisha_makeover/services/booking_service.dart';
import 'package:nisha_makeover/data/models/booking_model.dart';
import 'package:nisha_makeover/core/utils/date_formatter.dart';
import 'package:nisha_makeover/core/utils/pricing_calculator.dart';

class BookingDetailScreen extends StatelessWidget {
  final String bookingId;

  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Booking Details'),
      ),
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
                  const Icon(Icons.error_outline, size: 64, color: AppTheme.errorRed),
                  const SizedBox(height: 16),
                  Text('Error loading booking', style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            );
          }

          final booking = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.serviceName,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: 20),
                        _DetailRow(label: 'Date', value: DateFormatter.formatBookingDate(booking.bookingDate)),
                        const Divider(height: 24),
                        _DetailRow(label: 'Time', value: booking.timeSlot),
                        const Divider(height: 24),
                        _DetailRow(label: 'Service Type', value: booking.serviceType),
                        const Divider(height: 24),
                        _DetailRow(label: 'Location', value: booking.location),
                        if (booking.address != null) ...[
                          const Divider(height: 24),
                          _DetailRow(label: 'Address', value: booking.address!),
                        ],
                        const Divider(height: 24),
                        _DetailRow(label: 'Status', value: booking.status),
                        const Divider(height: 24),
                        _DetailRow(label: 'Payment Status', value: booking.paymentStatus),
                        if (booking.notes != null) ...[
                          const Divider(height: 24),
                          _DetailRow(label: 'Notes', value: booking.notes!),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Price Breakdown',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        _PriceRow(label: 'Base Price', amount: booking.basePrice),
                        if (booking.homeServicePrice > 0) ...[
                          const SizedBox(height: 8),
                          _PriceRow(label: 'Home Service', amount: booking.homeServicePrice),
                        ],
                        if (booking.travelExpense > 0) ...[
                          const SizedBox(height: 8),
                          _PriceRow(label: 'Travel Expense', amount: booking.travelExpense),
                        ],
                        if (booking.couponDiscount > 0) ...[
                          const SizedBox(height: 8),
                          _PriceRow(label: 'Coupon Discount', amount: -booking.couponDiscount, isDiscount: true),
                        ],
                        const Divider(height: 24),
                        _PriceRow(label: 'Total Paid', amount: booking.paidAmount, isTotal: true),
                      ],
                    ),
                  ),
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

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textLight)),
        ),
        Expanded(
          flex: 3,
          child: Text(value, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.right),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isTotal;
  final bool isDiscount;

  const _PriceRow({
    required this.label,
    required this.amount,
    this.isTotal = false,
    this.isDiscount = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(
          isDiscount ? '-${PricingCalculator.formatPrice(amount.abs())}' : PricingCalculator.formatPrice(amount),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: isTotal ? AppTheme.primaryPink : (isDiscount ? AppTheme.successGreen : AppTheme.textDark),
              ),
        ),
      ],
    );
  }
}

