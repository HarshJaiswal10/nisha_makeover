import 'package:flutter/material.dart';
import 'package:nisha_makeover/core/theme/app_theme.dart';
import 'package:nisha_makeover/core/constants/app_constants.dart';
import 'package:nisha_makeover/data/repositories/service_repository.dart';
import 'package:nisha_makeover/domain/entities/service_entity.dart';
import 'service_detail_screen.dart';

class ServicesScreen extends StatefulWidget {
  final String? initialCategory;

  const ServicesScreen({super.key, this.initialCategory});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final _serviceRepository = ServiceRepository();
  List<ServiceEntity> _services = [];
  String? _selectedCategory;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _loadServices();
  }

  Future<void> _loadServices() async {
    setState(() => _isLoading = true);
    try {
      final services = _selectedCategory != null
          ? await _serviceRepository.getServicesByCategory(_selectedCategory!)
          : await _serviceRepository.getAllServices();
      setState(() {
        _services = services;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Services'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Category Filter
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _CategoryChip(
                          label: 'All',
                          isSelected: _selectedCategory == null,
                          onTap: () {
                            setState(() => _selectedCategory = null);
                            _loadServices();
                          },
                        ),
                        const SizedBox(width: 8),
                        _CategoryChip(
                          label: AppConstants.categoryHair,
                          isSelected: _selectedCategory == AppConstants.categoryHair,
                          onTap: () {
                            setState(() => _selectedCategory = AppConstants.categoryHair);
                            _loadServices();
                          },
                        ),
                        const SizedBox(width: 8),
                        _CategoryChip(
                          label: AppConstants.categoryNails,
                          isSelected: _selectedCategory == AppConstants.categoryNails,
                          onTap: () {
                            setState(() => _selectedCategory = AppConstants.categoryNails);
                            _loadServices();
                          },
                        ),
                        const SizedBox(width: 8),
                        _CategoryChip(
                          label: AppConstants.categoryMakeup,
                          isSelected: _selectedCategory == AppConstants.categoryMakeup,
                          onTap: () {
                            setState(() => _selectedCategory = AppConstants.categoryMakeup);
                            _loadServices();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                // Services List
                Expanded(
                  child: _services.isEmpty
                      ? Center(
                          child: Text(
                            'No services found',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _services.length,
                          itemBuilder: (context, index) {
                            final service = _services[index];
                            return _ServiceListItem(
                              service: service,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ServiceDetailScreen(
                                      service: service,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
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
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primaryPink : AppTheme.textDark,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}

class _ServiceListItem extends StatelessWidget {
  final ServiceEntity service;
  final VoidCallback onTap;

  const _ServiceListItem({
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primaryPinkLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.spa,
                  color: AppTheme.primaryPink,
                  size: 40,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      service.description,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${service.basePriceMin.toStringAsFixed(0)} - ₹${service.basePriceMax.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.primaryPink,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

