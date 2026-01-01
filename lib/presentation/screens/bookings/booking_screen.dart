import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:nisha_makeover/domain/entities/service_entity.dart';
import 'package:nisha_makeover/core/theme/app_theme.dart';
import 'package:nisha_makeover/core/constants/app_constants.dart';
import 'package:nisha_makeover/core/utils/pricing_calculator.dart';
import 'package:nisha_makeover/core/utils/date_formatter.dart';
import 'package:nisha_makeover/services/booking_service.dart';
import 'package:nisha_makeover/services/payment_service.dart';
import 'package:nisha_makeover/services/auth_service.dart';
import 'package:nisha_makeover/services/notification_service.dart';
import 'booking_confirmation_screen.dart';

class BookingScreen extends StatefulWidget {
  final ServiceEntity service;

  const BookingScreen({super.key, required this.service});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTimeSlot;
  String _serviceType = AppConstants.serviceTypeSalon;
  String _location = AppConstants.locationUjjain;
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  final _bookingService = BookingService();
  final _paymentService = PaymentService();
  final _authService = AuthService();
  final _notificationService = NotificationService();
  bool _isLoading = false;

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    _paymentService.dispose();
    super.dispose();
  }

  Map<String, double> get _priceBreakdown {
    return PricingCalculator.getPriceBreakdown(
      service: widget.service,
      serviceType: _serviceType,
      location: _location,
    );
  }

  Future<void> _proceedToPayment() async {
    if (_selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a time slot')),
      );
      return;
    }

    if (_serviceType == AppConstants.serviceTypeHome &&
        _location == AppConstants.locationOutsideUjjain &&
        _addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your address')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await _authService.getCurrentUser();
      if (user == null) {
        throw Exception('User not logged in');
      }

      final priceBreakdown = _priceBreakdown;
      final totalAmount = priceBreakdown['total']!;

      // Initialize payment
      _paymentService.initialize(
        onSuccess: (response) async {
          // Create booking
          final booking = await _bookingService.createBooking(
            userId: user.id,
            serviceId: widget.service.id,
            serviceName: widget.service.name,
            bookingDate: _selectedDate,
            timeSlot: _selectedTimeSlot!,
            serviceType: _serviceType,
            location: _location,
            basePrice: priceBreakdown['basePrice']!,
            homeServicePrice: priceBreakdown['homeServicePrice']!,
            travelExpense: priceBreakdown['travelExpense']!,
            totalAmount: totalAmount,
            paidAmount: totalAmount,
            paymentStatus: AppConstants.paymentStatusSuccess,
            paymentMethod: AppConstants.paymentMethodRazorpay,
            paymentId: response.paymentId,
            address: _serviceType == AppConstants.serviceTypeHome
                ? _addressController.text
                : null,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
          );

          // Update payment status
          await _bookingService.updatePaymentStatus(
            booking.id,
            AppConstants.paymentStatusSuccess,
            response.paymentId,
          );

          // Send notification
          await _notificationService.sendBookingConfirmation(
            userId: user.id,
            bookingId: booking.id,
            serviceName: widget.service.name,
            bookingDate: _selectedDate,
          );

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => BookingConfirmationScreen(bookingId: booking.id),
              ),
            );
          }
        },
        onFailure: (response) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? 'Payment failed'),
              backgroundColor: AppTheme.errorRed,
            ),
          );
        },
      );

      // Open payment gateway
      await _paymentService.openCheckout(
        keyId: 'rzp_test_RyMfLKLUfqMqD0', // Test key
        amount: totalAmount,
        name: "Nisha's Makeup",
        description: widget.service.name,
        prefillContact: user.phoneNumber,
        prefillEmail: user.email ?? '',
        notes: {
          'service': widget.service.name,
          'booking_date': DateFormatter.formatDate(_selectedDate),
        },
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final priceBreakdown = _priceBreakdown;

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Book Service'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.service.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.service.category,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Date Selection
            Text(
              'Select Date',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Card(
              child: TableCalendar(
                firstDay: DateTime.now(),
                lastDay: DateTime.now().add(const Duration(days: 90)),
                focusedDay: _selectedDate,
                selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() => _selectedDate = selectedDay);
                },
                calendarStyle: CalendarStyle(
                  selectedDecoration: BoxDecoration(
                    color: AppTheme.primaryPink,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: AppTheme.primaryPinkLight,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Time Slot Selection
            Text(
              'Select Time',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.timeSlots.map((time) {
                final isSelected = _selectedTimeSlot == time;
                return ChoiceChip(
                  label: Text(time),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() => _selectedTimeSlot = selected ? time : null);
                  },
                  selectedColor: AppTheme.primaryPinkLight,
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.primaryPink : AppTheme.textDark,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            // Service Type
            Text(
              'Service Type',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text(AppConstants.serviceTypeSalon),
                    selected: _serviceType == AppConstants.serviceTypeSalon,
                    onSelected: (selected) {
                      setState(() => _serviceType = AppConstants.serviceTypeSalon);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ChoiceChip(
                    label: const Text(AppConstants.serviceTypeHome),
                    selected: _serviceType == AppConstants.serviceTypeHome,
                    onSelected: (selected) {
                      setState(() => _serviceType = AppConstants.serviceTypeHome);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Location (only for home service)
            if (_serviceType == AppConstants.serviceTypeHome) ...[
              Text(
                'Location',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text(AppConstants.locationUjjain),
                      selected: _location == AppConstants.locationUjjain,
                      onSelected: (selected) {
                        setState(() => _location = AppConstants.locationUjjain);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text(AppConstants.locationOutsideUjjain),
                      selected: _location == AppConstants.locationOutsideUjjain,
                      onSelected: (selected) {
                        setState(() => _location = AppConstants.locationOutsideUjjain);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (_location == AppConstants.locationOutsideUjjain) ...[
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    hintText: 'Enter your complete address',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
              ],
            ],
            const SizedBox(height: 24),
            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Additional Notes (Optional)',
                hintText: 'Any special requirements...',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            // Price Breakdown
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price Breakdown',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    _PriceRow(
                      label: 'Base Price',
                      amount: priceBreakdown['basePrice']!,
                    ),
                    if (priceBreakdown['homeServicePrice']! > 0) ...[
                      const SizedBox(height: 8),
                      _PriceRow(
                        label: 'Home Service',
                        amount: priceBreakdown['homeServicePrice']!,
                      ),
                    ],
                    if (priceBreakdown['travelExpense']! > 0) ...[
                      const SizedBox(height: 8),
                      _PriceRow(
                        label: 'Travel Expense',
                        amount: priceBreakdown['travelExpense']!,
                      ),
                    ],
                    const Divider(height: 24),
                    _PriceRow(
                      label: 'Total',
                      amount: priceBreakdown['total']!,
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppTheme.white,
          boxShadow: [
            BoxShadow(
              color: AppTheme.dividerGrey,
              blurRadius: 4,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _proceedToPayment,
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.white),
                    ),
                  )
                : Text('Pay ₹${priceBreakdown['total']!.toStringAsFixed(0)}'),
          ),
        ),
      ),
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
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
        ),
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

