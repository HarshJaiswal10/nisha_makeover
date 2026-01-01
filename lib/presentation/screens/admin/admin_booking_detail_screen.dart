import 'package:flutter/material.dart';
import 'package:nisha_makeover/core/constants/app_constants.dart';
import 'package:nisha_makeover/core/theme/app_theme.dart';
import 'package:nisha_makeover/core/utils/date_formatter.dart';
import 'package:nisha_makeover/core/utils/pricing_calculator.dart';
import 'package:nisha_makeover/data/models/booking_model.dart';
import 'package:nisha_makeover/services/booking_service.dart';

class AdminBookingDetailScreen extends StatefulWidget {
  final String bookingId;

  const AdminBookingDetailScreen({super.key, required this.bookingId});

  @override
  State<AdminBookingDetailScreen> createState() => _AdminBookingDetailScreenState();
}

class _AdminBookingDetailScreenState extends State<AdminBookingDetailScreen> {
  final _bookingService = BookingService();
  BookingModel? _booking;
  bool _isLoading = true;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _loadBooking();
  }

  Future<void> _loadBooking() async {
    setState(() => _isLoading = true);
    try {
      final booking = await _bookingService.getBookingById(widget.bookingId);
      setState(() {
        _booking = booking;
        _selectedStatus = booking?.status;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _updateStatus() async {
    if (_selectedStatus == null || _booking == null) return;

    try {
      await _bookingService.updateBookingStatus(widget.bookingId, _selectedStatus!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status updated successfully')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Booking Details'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _booking == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: AppTheme.errorRed),
                      const SizedBox(height: 16),
                      Text('Error loading booking', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Booking Info
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _booking!.serviceName,
                                style: Theme.of(context).textTheme.displaySmall,
                              ),
                              const SizedBox(height: 20),
                              _DetailRow(label: 'Date', value: DateFormatter.formatBookingDate(_booking!.bookingDate)),
                              const Divider(height: 24),
                              _DetailRow(label: 'Time', value: _booking!.timeSlot),
                              const Divider(height: 24),
                              _DetailRow(label: 'Service Type', value: _booking!.serviceType),
                              const Divider(height: 24),
                              _DetailRow(label: 'Location', value: _booking!.location),
                              if (_booking!.address != null) ...[
                                const Divider(height: 24),
                                _DetailRow(label: 'Address', value: _booking!.address!),
                              ],
                              const Divider(height: 24),
                              _DetailRow(label: 'Payment Status', value: _booking!.paymentStatus),
                              if (_booking!.notes != null) ...[
                                const Divider(height: 24),
                                _DetailRow(label: 'Notes', value: _booking!.notes!),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Price Breakdown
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
                              _PriceRow(label: 'Base Price', amount: _booking!.basePrice),
                              if (_booking!.homeServicePrice > 0) ...[
                                const SizedBox(height: 8),
                                _PriceRow(label: 'Home Service', amount: _booking!.homeServicePrice),
                              ],
                              if (_booking!.travelExpense > 0) ...[
                                const SizedBox(height: 8),
                                _PriceRow(label: 'Travel Expense', amount: _booking!.travelExpense),
                              ],
                              const Divider(height: 24),
                              _PriceRow(label: 'Total Paid', amount: _booking!.paidAmount, isTotal: true),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Status Update
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Update Status',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                value: _selectedStatus,
                                decoration: const InputDecoration(
                                  labelText: 'Booking Status',
                                ),
                                items: [
                                  AppConstants.bookingStatusPending,
                                  AppConstants.bookingStatusConfirmed,
                                  AppConstants.bookingStatusCompleted,
                                  AppConstants.bookingStatusCancelled,
                                ].map((status) {
                                  return DropdownMenuItem(
                                    value: status,
                                    child: Text(status),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() => _selectedStatus = value);
                                },
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: _updateStatus,
                                child: const Text('Update Status'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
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

  const _PriceRow({
    required this.label,
    required this.amount,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(
          PricingCalculator.formatPrice(amount),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: isTotal ? AppTheme.primaryPink : AppTheme.textDark,
              ),
        ),
      ],
    );
  }
}

