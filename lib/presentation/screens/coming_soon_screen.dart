import 'package:flutter/material.dart';
import 'package:nisha_makeover/core/theme/app_theme.dart';
import 'package:nisha_makeover/l10n/app_localizations.dart';

class ComingSoonScreen extends StatelessWidget {
  final String featureName;

  const ComingSoonScreen({
    super.key,
    required this.featureName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: Text(featureName),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppTheme.primaryPinkLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.construction,
                  size: 60,
                  color: AppTheme.primaryPink,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                AppLocalizations.comingSoon,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.primaryPink,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                '$featureName ${AppLocalizations.comingSoon.toLowerCase()}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.textLight,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'We are working hard to bring you this feature soon!',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.back),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

