
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoder_pro/geocoder_pro.dart';

import '../constants.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/app_animations.dart';

import 'home_screen.dart';
import 'add_report_screen.dart';
import 'map_screen.dart';
import 'my_report_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const String id = 'profile_screen';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? get _user => FirebaseAuth.instance.currentUser;

  String _location = 'Getting your location...';
  bool _isLoadingLocation = false;
  bool _isUpdatingName = false;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  String _getUserName(User? user) {
    final name = user?.displayName?.trim();

    if (name != null && name.isNotEmpty) {
      return name;
    }

    return user?.email?.split('@').first ?? 'User';
  }

  Future<void> _getLocation() async {
    if (!mounted) return;

    setState(() {
      _isLoadingLocation = true;
      _location = 'Getting your location...';
    });

    try {
      bool serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission was not granted.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      String locationText =
          '${position.latitude.toStringAsFixed(5)}, '
          '${position.longitude.toStringAsFixed(5)}';

      try {
        final place = await GeocoderPro.nominatim()
            .getDataFromCoordinates(
          latitude: position.latitude,
          longitude: position.longitude,
        );

        if (place != null) {
          final parts = [
            place.city,
            place.country,
          ]
              .whereType<String>()
              .where((value) => value.trim().isNotEmpty)
              .toList();

          if (parts.isNotEmpty) {
            locationText = parts.join(', ');
          } else if (place.formattedAddress.trim().isNotEmpty) {
            locationText = place.formattedAddress;
          }
        }
      } catch (_) {
        // Show coordinates if the address lookup fails.
      }

      if (!mounted) return;

      setState(() {
        _location = locationText;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _location = 'Location unavailable. Tap to retry.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  Future<void> _editProfile() async {
    final user = _user;

    if (user == null) return;

    final controller = TextEditingController(
      text: user.displayName ?? '',
    );

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 50,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'Enter your name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (newName == null || newName.trim().isEmpty) return;

    setState(() {
      _isUpdatingName = true;
    });

    try {
      await user.updateDisplayName(newName.trim());
      await user.reload();

      if (!mounted) return;

      setState(() {});

      _showMessage(context, 'Name updated successfully.');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      _showMessage(
        context,
        e.message ?? 'Could not update your name.',
      );
    } catch (_) {
      if (!mounted) return;

      _showMessage(context, 'Could not update your name.');
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingName = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        LoginScreen.id,
            (route) => false,
      );
    } catch (_) {
      if (!mounted) return;

      _showMessage(context, 'Could not log out. Please try again.');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final userName = _getUserName(user);
    final email = user?.email ?? 'No email available';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryBurgundy,
        foregroundColor: kWhite,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: kWhite,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kSpacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header
              FadeSlideIn(
                child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(kSpacingL),
                decoration: BoxDecoration(
                  color: kPrimaryBurgundy,
                  borderRadius: BorderRadius.circular(
                    kDefaultRadius,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        color: kSoftPink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_outline,
                        size: 52,
                        color: kPrimaryBurgundy,
                      ),
                    ),
                    const SizedBox(height: kSpacingM),
                    Text(
                      userName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: kWhite,
                      ),
                    ),
                    const SizedBox(height: kSpacingXS),
                    const Text(
                      'Smart City Citizen',
                      style: TextStyle(
                        fontSize: 14,
                        color: kSoftPink,
                      ),
                    ),
                    const SizedBox(height: kSpacingM),
                    OutlinedButton.icon(
                      onPressed:
                      _isUpdatingName ? null : _editProfile,
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 18,
                      ),
                      label: Text(
                        _isUpdatingName
                            ? 'Saving...'
                            : 'Edit Profile',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kWhite,
                        side: const BorderSide(
                          color: kWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ),

              const SizedBox(height: kSpacingXL),

              // Personal Information
              const FadeSlideIn(
                delay: Duration(milliseconds: 120),
                child: Text(
                'Personal Information',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kDeepBurgundy,
                ),
              ),
              ),

              const SizedBox(height: kSpacingM),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(kSpacingM),
                decoration: BoxDecoration(
                  color: kWhite,
                  borderRadius: BorderRadius.circular(
                    kDefaultRadius,
                  ),
                  border: Border.all(color: kBorderColor),
                ),
                child: Column(
                  children: [
                    _ProfileInfoRow(
                      icon: Icons.person_outline,
                      title: 'Full Name',
                      value: userName,
                    ),
                    const Divider(
                      height: kSpacingXL,
                      color: kBorderColor,
                    ),
                    _ProfileInfoRow(
                      icon: Icons.email_outlined,
                      title: 'Email Address',
                      value: email,
                    ),
                    const Divider(
                      height: kSpacingXL,
                      color: kBorderColor,
                    ),
                    InkWell(
                      onTap: _isLoadingLocation
                          ? null
                          : _getLocation,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: kPrimaryBurgundy,
                            size: 26,
                          ),
                          const SizedBox(width: kSpacingM),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Current Location',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: kSecondaryTextColor,
                                  ),
                                ),
                                const SizedBox(height: kSpacingXS),
                                Text(
                                  _location,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: kDeepBurgundy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_isLoadingLocation)
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          else
                            const Icon(
                              Icons.refresh,
                              color: kSecondaryTextColor,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: kSpacingXL),

              // Activity Statistics
              const Text(
                'My Activity',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kDeepBurgundy,
                ),
              ),

              const SizedBox(height: kSpacingM),

              // User's Reports Statistics from Firestore
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: user == null
                    ? const Stream<
                    QuerySnapshot<Map<String, dynamic>>
                >.empty()
                    : FirebaseFirestore.instance
                    .collection('reports')
                    .where('userId', isEqualTo: user.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text(
                      'Could not load your activity statistics.',
                      style: TextStyle(color: kRed),
                    );
                  }

                  final reports = snapshot.data?.docs ?? [];

                  final totalReports = reports.length;

                  final pendingReports = reports.where((report) {
                    return report.data()['status'] == 'Pending';
                  }).length;

                  final resolvedReports = reports.where((report) {
                    return report.data()['status'] == 'Resolved';
                  }).length;

                  return Row(
                    children: [
                      Expanded(
                        child: _ActivityCard(
                          title: 'Total',
                          value: '$totalReports',
                          icon: Icons.description_outlined,
                          color: kPrimaryBurgundy,
                        ),
                      ),
                      const SizedBox(width: kSpacingS),
                      Expanded(
                        child: _ActivityCard(
                          title: 'Pending',
                          value: '$pendingReports',
                          icon: Icons.access_time,
                          color: kGold,
                        ),
                      ),
                      const SizedBox(width: kSpacingS),
                      Expanded(
                        child: _ActivityCard(
                          title: 'Resolved',
                          value: '$resolvedReports',
                          icon: Icons.check_circle_outline,
                          color: kRoseBurgundy,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: kSpacingXL),

              // Account Settings
              const Text(
                'Account Settings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kDeepBurgundy,
                ),
              ),

              const SizedBox(height: kSpacingM),

              _ProfileOption(
                icon: Icons.description_outlined,
                title: 'My Reports',
                subtitle: 'View and track your reports',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    MyReportsScreen.id,
                  );
                },
              ),

              const SizedBox(height: kSpacingS),

              _ProfileOption(
                icon: Icons.settings_outlined,
                title: 'App Settings',
                subtitle: 'Manage your app preferences',
                onTap: () {},
              ),

              const SizedBox(height: kSpacingS),

              _ProfileOption(
                icon: Icons.help_outline,
                title: 'Help & Support',
                subtitle: 'Get help using City Fix',
                onTap: () {},
              ),

              const SizedBox(height: kSpacingS),

              _ProfileOption(
                icon: Icons.logout,
                title: 'Log Out',
                subtitle: 'Sign out of your account',
                onTap: _logout,
              ),

              const SizedBox(height: kSpacingM),
            ],
          ),
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 3,
        onTap: (index) {
          if (index == 3) return;

          if (index == 0) {
            Navigator.pushNamed(context, HomeScreen.id);
          } else if (index == 1) {
            Navigator.pushNamed(
              context,
              AddReportScreen.id,
            );
          } else if (index == 2) {
            Navigator.pushNamed(
              context,
              MapScreen.id,
            );
          }
        },
      ),
    );
  }
}

// Personal Information Row
class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: kPrimaryBurgundy,
          size: 26,
        ),
        const SizedBox(width: kSpacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: kSecondaryTextColor,
                ),
              ),
              const SizedBox(height: kSpacingXS),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: kDeepBurgundy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Activity Statistics Card
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: kSpacingM,
        horizontal: kSpacingS,
      ),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kDefaultRadius),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: kSpacingS),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: kDeepBurgundy,
            ),
          ),
          const SizedBox(height: kSpacingXS),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: kSecondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

// Account Option Card
class _ProfileOption extends StatelessWidget {
  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(kDefaultRadius),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(kSpacingM),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(kDefaultRadius),
          border: Border.all(color: kBorderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(kSpacingS),
              decoration: BoxDecoration(
                color: kSoftPink,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: kPrimaryBurgundy,
                size: 24,
              ),
            ),
            const SizedBox(width: kSpacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: kDeepBurgundy,
                    ),
                  ),
                  const SizedBox(height: kSpacingXS),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: kSecondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: kSecondaryTextColor,
            ),
          ],
        ),
      ),
    );
  }
}
