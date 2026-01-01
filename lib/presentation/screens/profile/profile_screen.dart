import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:nisha_makeover/core/theme/app_theme.dart';
import 'package:nisha_makeover/l10n/app_localizations.dart';
import 'package:nisha_makeover/services/auth_service.dart';
import 'package:nisha_makeover/services/firebase_service.dart';
import 'package:nisha_makeover/data/models/user_model.dart';
import '../coming_soon_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    setState(() => _isLoading = true);
    try {
      final user = await _authService.getCurrentUser();
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.logout),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.logout),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.signOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
  }

  Future<void> _showLanguageDialog(BuildContext context) async {
    final selectedLanguage = await showDialog<Locale>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.language),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(AppLocalizations.english),
              leading: Radio<Locale>(
                value: const Locale('en'),
                groupValue: context.locale,
                onChanged: (value) => Navigator.pop(context, value),
              ),
            ),
            ListTile(
              title: Text(AppLocalizations.hindi),
              leading: Radio<Locale>(
                value: const Locale('hi'),
                groupValue: context.locale,
                onChanged: (value) => Navigator.pop(context, value),
              ),
            ),
          ],
        ),
      ),
    );

    if (selectedLanguage != null && selectedLanguage != context.locale) {
      context.setLocale(selectedLanguage);
      // Save language preference
      if (_user != null) {
        await _authService.updateUserProfile(
          userId: _user!.id,
        );
        // Update user language in Firestore
        await FirebaseService.firestore
            .collection('users')
            .doc(_user!.id)
            .update({'language': selectedLanguage.languageCode});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: Text(AppLocalizations.profile),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _user == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: AppTheme.errorRed),
                      const SizedBox(height: 16),
                      Text('Error loading profile', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Profile Header
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppTheme.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: AppTheme.primaryPinkLight,
                              child: _user!.profileImageUrl != null
                                  ? ClipOval(
                                      child: Image.network(_user!.profileImageUrl!),
                                    )
                                  : Icon(
                                      Icons.person,
                                      size: 50,
                                      color: AppTheme.primaryPink,
                                    ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _user!.name ?? 'User',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _user!.phoneNumber,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Profile Options
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.person, color: AppTheme.primaryPink),
                              title: Text(AppLocalizations.myProfile),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                // Navigate to edit profile
                              },
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.notifications, color: AppTheme.primaryPink),
                              title: Text(AppLocalizations.notifications),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ComingSoonScreen(
                                      featureName: AppLocalizations.notifications,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.language, color: AppTheme.primaryPink),
                              title: Text(AppLocalizations.language),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    context.locale.languageCode == 'hi'
                                        ? AppLocalizations.hindi
                                        : AppLocalizations.english,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_ios, size: 16),
                                ],
                              ),
                              onTap: () {
                                _showLanguageDialog(context);
                              },
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.local_offer, color: AppTheme.primaryPink),
                              title: Text(AppLocalizations.coupons),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ComingSoonScreen(
                                      featureName: AppLocalizations.coupons,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.card_giftcard, color: AppTheme.primaryPink),
                              title: Text(AppLocalizations.giftCards),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ComingSoonScreen(
                                      featureName: AppLocalizations.giftCards,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.cancel, color: AppTheme.primaryPink),
                              title: Text(AppLocalizations.cancellationPolicy),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ComingSoonScreen(
                                      featureName: AppLocalizations.cancellationPolicy,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Logout Button
                      OutlinedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout),
                        label: Text(AppLocalizations.logout),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.errorRed,
                          side: const BorderSide(color: AppTheme.errorRed),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

