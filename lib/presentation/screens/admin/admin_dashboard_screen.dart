import 'package:flutter/material.dart';
import 'package:nisha_makeover/core/constants/app_constants.dart';
import 'package:nisha_makeover/core/theme/app_theme.dart';
import 'package:nisha_makeover/core/utils/date_formatter.dart';
import 'package:nisha_makeover/core/utils/pricing_calculator.dart';
import 'package:nisha_makeover/data/models/booking_model.dart';
import 'package:nisha_makeover/services/booking_service.dart';
import 'admin_booking_detail_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _bookingService = BookingService();
  List<BookingModel> _bookings = [];
  bool _isLoading = true;
  String? _selectedStatus;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    try {
      final bookings = await _bookingService.getAllBookings(
        status: _selectedStatus,
        startDate: _selectedDate,
      );
      setState(() {
        _bookings = bookings;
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

  List<BookingModel> get _filteredBookings {
    if (_selectedStatus == null) return _bookings;
    return _bookings.where((b) => b.status == _selectedStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _bookings.where((b) => b.status == AppConstants.bookingStatusPending).length;
    final confirmedCount = _bookings.where((b) => b.status == AppConstants.bookingStatusConfirmed).length;
    final completedCount = _bookings.where((b) => b.status == AppConstants.bookingStatusCompleted).length;

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBookings,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Stats Cards
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Pending',
                          count: pendingCount,
                          color: AppTheme.warningOrange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Confirmed',
                          count: confirmedCount,
                          color: AppTheme.successGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Completed',
                          count: completedCount,
                          color: AppTheme.primaryPink,
                        ),
                      ),
                    ],
                  ),
                ),
                // Filters
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _StatusChip(
                          label: 'All',
                          isSelected: _selectedStatus == null,
                          onTap: () {
                            setState(() => _selectedStatus = null);
                            _loadBookings();
                          },
                        ),
                        const SizedBox(width: 8),
                        _StatusChip(
                          label: AppConstants.bookingStatusPending,
                          isSelected: _selectedStatus == AppConstants.bookingStatusPending,
                          onTap: () {
                            setState(() => _selectedStatus = AppConstants.bookingStatusPending);
                            _loadBookings();
                          },
                        ),
                        const SizedBox(width: 8),
                        _StatusChip(
                          label: AppConstants.bookingStatusConfirmed,
                          isSelected: _selectedStatus == AppConstants.bookingStatusConfirmed,
                          onTap: () {
                            setState(() => _selectedStatus = AppConstants.bookingStatusConfirmed);
                            _loadBookings();
                          },
                        ),
                        const SizedBox(width: 8),
                        _StatusChip(
                          label: AppConstants.bookingStatusCompleted,
                          isSelected: _selectedStatus == AppConstants.bookingStatusCompleted,
                          onTap: () {
                            setState(() => _selectedStatus = AppConstants.bookingStatusCompleted);
                            _loadBookings();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                // Bookings List
                Expanded(
                  child: _filteredBookings.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 64,
                                color: AppTheme.textGrey,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No bookings found',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadBookings,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredBookings.length,
                            itemBuilder: (context, index) {
                              final booking = _filteredBookings[index];
                              return _AdminBookingCard(
                                booking: booking,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AdminBookingDetailScreen(bookingId: booking.id),
                                    ),
                                  ).then((_) => _loadBookings());
                                },
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _StatCard({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.primaryPinkLight,
      checkmarkColor: AppTheme.primaryPink,
    );
  }
}

class _AdminBookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;

  const _AdminBookingCard({
    required this.booking,
    required this.onTap,
  });

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.bookingStatusPending:
        return AppTheme.warningOrange;
      case AppConstants.bookingStatusConfirmed:
        return AppTheme.successGreen;
      case AppConstants.bookingStatusCompleted:
        return AppTheme.primaryPink;
      case AppConstants.bookingStatusCancelled:
        return AppTheme.errorRed;
      default:
        return AppTheme.textGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      booking.serviceName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(booking.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      booking.status,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: _getStatusColor(booking.status),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: AppTheme.textLight),
                  const SizedBox(width: 8),
                  Text(
                    DateFormatter.formatDate(booking.bookingDate),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.access_time, size: 16, color: AppTheme.textLight),
                  const SizedBox(width: 8),
                  Text(
                    booking.timeSlot,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${booking.serviceType} - ${booking.location}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    PricingCalculator.formatPrice(booking.paidAmount),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.primaryPink,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

