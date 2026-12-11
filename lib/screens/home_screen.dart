import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:geolocator/geolocator.dart';
import 'package:geocoder_pro/geocoder_pro.dart';

import '../constants.dart';
import '../widgets/stat_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/app_animations.dart';

import 'add_report_screen.dart';
import 'map_screen.dart';
import 'my_report_screen.dart';
import 'profile_screen.dart';
import 'city_insights_screen.dart';

class HomeScreen extends StatelessWidget {
  static const String id = 'home_screen';

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the current Firebase user
    final user = FirebaseAuth.instance.currentUser;

    // Get the user's name from Firebase
    final userName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : user?.email?.split('@').first ?? 'User';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 900,
              ),
              child: Padding(
                padding: const EdgeInsets.all(kSpacingM),
                child: FadeIn(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(kSpacingL),
                      decoration: BoxDecoration(
                        color: kPrimaryBurgundy,
                        borderRadius: BorderRadius.circular(
                          kDefaultRadius,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Hello, $userName!',
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: kWhite,
                                      ),
                                    ),
                                    const SizedBox(height: kSpacingS),
                                    const Text(
                                      "Let's make our city cleaner "
                                          'and better.',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: kSoftPink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: kSpacingM),

                          // Location
                          const CurrentLocationWidget(),
                        ],
                      ),
                    ),

                    const SizedBox(height: kSpacingXL),

                    // Reports Overview
                    const Text(
                      'Reports Overview',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: kDeepBurgundy,
                      ),
                    ),

                    const SizedBox(height: kSpacingM),

                    // Dynamic Statistics from Firebase
                    // Show only the current user's reports
                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('reports')
                          .where(
                        'userId',
                        isEqualTo: user?.uid,
                      )
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text(
                            'Could not load reports statistics.',
                            style: TextStyle(color: kRed),
                          );
                        }

                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final reports = snapshot.data?.docs ?? [];

                        final totalReports = reports.length;
                        final pendingReports = reports.where((report) {
                          return report.data()['status'] == 'Pending';
                        }).length;

                        final inProgressReports = reports.where((report) {
                          return report.data()['status'] == 'In Progress';
                        }).length;

                        final resolvedReports = reports.where((report) {
                          return report.data()['status'] == 'Resolved';
                        }).length;

                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: StatCard(
                                    title: 'Total Reports',
                                    value: '$totalReports',
                                    icon: Icons.description_outlined,
                                    color: kPrimaryBurgundy,
                                  ),
                                ),
                                const SizedBox(width: kSpacingS),
                                Expanded(
                                  child: StatCard(
                                    title: 'Pending',
                                    value: '$pendingReports',
                                    icon: Icons.hourglass_empty,
                                    color: kRed,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: kSpacingS),
                            Row(
                              children: [
                                Expanded(
                                  child: StatCard(
                                    title: 'In Progress',
                                    value: '$inProgressReports',
                                    icon: Icons.access_time,
                                    color: kGold,
                                  ),
                                ),
                                const SizedBox(width: kSpacingS),
                                Expanded(
                                  child: StatCard(
                                    title: 'Solved',
                                    value: '$resolvedReports',
                                    icon: Icons.check_circle_outline,
                                    color: kRoseBurgundy,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: kSpacingXL),

                    // Quick Actions
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: kDeepBurgundy,
                      ),
                    ),

                    const SizedBox(height: kSpacingM),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: QuickActionCard(
                            title: 'My Reports',
                            subtitle: 'Track your submitted reports.',
                            icon: Icons.description_outlined,
                            actionLabel: 'View reports',
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                MyReportsScreen.id,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: kSpacingM),
                        Expanded(
                          child: QuickActionCard(
                            title: 'City Insights',
                            subtitle: "Discover your city's progress.",
                            icon: Icons.bar_chart,
                            actionLabel: 'Explore insights',
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                CityInsightsScreen.id,
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: kSpacingM),
                  ],
                ),
                ),
              ),
            ),
          ),
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
            // Already on Home
              break;

            case 1:
              Navigator.pushNamed(
                context,
                AddReportScreen.id,
              );
              break;

            case 2:
              Navigator.pushNamed(
                context,
                MapScreen.id,
              );
              break;

            case 3:
              Navigator.pushNamed(
                context,
                ProfileScreen.id,
              );
              break;
          }
        },
      ),
    );
  }
}

class CurrentLocationWidget extends StatefulWidget {
  const CurrentLocationWidget({super.key});

  @override
  State<CurrentLocationWidget> createState() =>
      _CurrentLocationWidgetState();
}

class _CurrentLocationWidgetState
    extends State<CurrentLocationWidget> {
  String _location = 'Tap to detect your location';
  bool _isLoading = false;

  Future<void> _getLocation() async {
    setState(() {
      _isLoading = true;
      _location = 'Finding your location...';
    });

    try {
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
        // Keep the coordinates if the address cannot be found.
      }

      if (!mounted) return;

      setState(() {
        _location = locationText;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _location = 'Unable to get location. Tap to try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _isLoading ? null : _getLocation,
      child: Row(
        children: [
          const Icon(
            Icons.location_on_outlined,
            color: kWhite,
            size: 20,
          ),
          const SizedBox(width: kSpacingXS),
          Expanded(
            child: Text(
              _isLoading ? 'Finding your location...' : _location,
              style: const TextStyle(
                color: kWhite,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (_isLoading)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: kWhite,
              ),
            ),
        ],
      ),
    );
  }
}