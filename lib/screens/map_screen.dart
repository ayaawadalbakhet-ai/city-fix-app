
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants.dart';
import '../widgets/app_animations.dart';

class MapScreen extends StatefulWidget {
  static const String id = 'map_screen';

  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  LatLng _currentLocation = const LatLng(31.9539, 35.9106);

  bool _isGettingLocation = false;

  Future<void> _goToCurrentLocation() async {
    setState(() {
      _isGettingLocation = true;
    });

    try {
      final serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Please enable your location service.');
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

      final position = await Geolocator.getCurrentPosition();

      final location = LatLng(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _currentLocation = location;
      });

      _mapController.move(location, 16);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not get location: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Resolved':
        return kPrimaryBurgundy;
      case 'In Progress':
        return kGold;
      default:
        return kRed;
    }
  }
  IconData _reportIcon(String reportType) {
    switch (reportType) {
      case 'Waste':
        return Icons.delete_outline;

      case 'Electricity':
        return Icons.electrical_services;

      case 'Public Property Damage':
        return Icons.account_balance_outlined;

      case 'Road Issues':
        return Icons.add_road;

      default:
        return Icons.report_problem_outlined;
    }
  }

  void _showReportDetails(
      Map<String, dynamic> report,
      ) {
    final reportType =
        report['reportType']?.toString() ?? 'Other';

    final description =
        report['description']?.toString() ?? '';

    final location =
        report['location']?.toString() ?? 'Unknown location';

    final status =
        report['status']?.toString() ?? 'Pending';

    final statusColor = _statusColor(status);

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: kWhite,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(kSpacingL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.report_problem_outlined,
                      color: kPrimaryBurgundy,
                      size: 32,
                    ),
                    const SizedBox(width: kSpacingM),
                    Expanded(
                      child: Text(
                        reportType,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: kDeepBurgundy,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: kSpacingL),

                const Text(
                  'Category',
                  style: TextStyle(
                    color: kSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: kSpacingXS),
                Text(
                  reportType,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: kTextColor,
                  ),
                ),

                const SizedBox(height: kSpacingM),

                const Text(
                  'Location',
                  style: TextStyle(
                    color: kSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: kSpacingXS),
                Text(
                  location,
                  style: const TextStyle(color: kTextColor),
                ),

                const SizedBox(height: kSpacingM),

                const Text(
                  'Description',
                  style: TextStyle(
                    color: kSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: kSpacingXS),
                Text(
                  description.isEmpty
                      ? 'No description provided.'
                      : description,
                  style: const TextStyle(color: kTextColor),
                ),

                const SizedBox(height: kSpacingM),

                Row(
                  children: [
                    const Text(
                      'Status: ',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: kTextColor,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: kSpacingL),

                SizedBox(
                  width: double.infinity,
                  height: kButtonHeight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryBurgundy,
                      foregroundColor: kWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          kDefaultRadius,
                        ),
                      ),
                    ),
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryBurgundy,
        iconTheme: const IconThemeData(color: kWhite),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'City Map',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: kWhite,
          ),
        ),
        centerTitle: true,
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('publicReports')
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(kSpacingL),
                child: Text(
                  'Could not load reports from Firebase.\n'
                      '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SoftLoader(),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          // Keep only reports that have real coordinates.
          final locatedReports = documents.where((document) {
            final data = document.data();

            final latitude = data['latitude'];
            final longitude = data['longitude'];

            return latitude is num &&
                longitude is num &&
                latitude >= -90 &&
                latitude <= 90 &&
                longitude >= -180 &&
                longitude <= 180;
          }).toList();

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _currentLocation,
                  initialZoom: 13,
                  minZoom: 3,
                  maxZoom: 18,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.city_fix_app',
                  ),

                  MarkerLayer(
                    markers: [
                      ...locatedReports.map((document) {
                        final report = document.data();

                        final latitude =
                        (report['latitude'] as num).toDouble();

                        final longitude =
                        (report['longitude'] as num).toDouble();

                        final status =
                            report['status']?.toString() ?? 'Pending';
                        final reportType =
                            report['reportType']?.toString() ?? 'Other';

                        final icon = _reportIcon(reportType);

                        final color = _statusColor(status);

                        return Marker(
                          point: LatLng(latitude, longitude),
                          width: 48,
                          height: 48,
                          child: GestureDetector(
                            onTap: () => _showReportDetails(report),
                            child: Icon(
                                icon,
                                color: color,
                                size: 35,
                              ),
                          ),
                        );
                      }),

                      Marker(
                        point: _currentLocation,
                        width: 44,
                        height: 44,
                        child: const Icon(
                          Icons.my_location,
                          color: kPrimaryBurgundy,
                          size: 32,
                        ),
                      ),
                    ],
                  ),

                  RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution(
                        'OpenStreetMap contributors',
                      ),
                    ],
                  ),
                ],
              ),
              Positioned(
                right: kSpacingM,
                bottom: kSpacingL,
                child: FloatingActionButton(
                  heroTag: 'current_location_button',
                  backgroundColor: kWhite,
                  foregroundColor: kPrimaryBurgundy,
                  onPressed: _isGettingLocation
                      ? null
                      : _goToCurrentLocation,
                  child: _isGettingLocation
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.my_location),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
