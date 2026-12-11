
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants.dart';
import '../widgets/app_animations.dart';
import 'web_camera_screen.dart';

class ConfirmReportScreen extends StatefulWidget {
  const ConfirmReportScreen({
    super.key,
    required this.reportType,
  });

  final String reportType;

  @override
  State<ConfirmReportScreen> createState() =>
      _ConfirmReportScreenState();
}

class _ConfirmReportScreenState
    extends State<ConfirmReportScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _descriptionController =
  TextEditingController();

  final TextEditingController _locationController =
  TextEditingController();

  Uint8List? _imageBytes;

  // Report coordinates.
  double? _latitude;
  double? _longitude;

  bool _isGettingLocation = false;
  bool _isSubmitting = false;

  // Open gallery to choose an existing photo.
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
      });
    } catch (error) {
      debugPrint('Gallery error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open gallery: $error'),
        ),
      );
    }
  }

  // Open the live camera screen.
  Future<void> _openCamera() async {
    try {
      final Uint8List? bytes =
      await Navigator.push<Uint8List>(
        context,
        MaterialPageRoute(
          builder: (_) => const WebCameraScreen(),
        ),
      );

      if (bytes == null || !mounted) return;

      setState(() {
        _imageBytes = bytes;
      });
    } catch (error) {
      debugPrint('Camera error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open camera: $error'),
        ),
      );
    }
  }

  // Get current location and convert it into a readable address.
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isGettingLocation = true;
    });

    try {
      final serviceEnabled =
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
        throw Exception(
          'Location permission was not granted. '
              'Allow location access in your browser settings.',
        );
      }

      final Position position =
      await Geolocator.getCurrentPosition();

      String address =
          '${position.latitude.toStringAsFixed(5)}, '
          '${position.longitude.toStringAsFixed(5)}';

      try {
        final uri = Uri.https(
          'nominatim.openstreetmap.org',
          '/reverse',
          {
            'format': 'jsonv2',
            'lat': position.latitude.toString(),
            'lon': position.longitude.toString(),
            'zoom': '18',
            'addressdetails': '1',
            'accept-language': 'ar',
          },
        );

        final response = await http.get(uri);

        if (response.statusCode == 200) {
          final data =
          jsonDecode(response.body) as Map<String, dynamic>;

          final addressData =
          data['address'] as Map<String, dynamic>?;

          if (addressData != null) {
            final street = addressData['road'] ??
                addressData['pedestrian'] ??
                addressData['residential'];

            final area = addressData['neighbourhood'] ??
                addressData['suburb'] ??
                addressData['quarter'];

            final city = addressData['city'] ??
                addressData['town'] ??
                addressData['village'] ??
                addressData['municipality'];

            final parts = <String>[];

            for (final item in [street, area, city]) {
              if (item is String &&
                  item.trim().isNotEmpty &&
                  !parts.contains(item.trim())) {
                parts.add(item.trim());
              }
            }

            if (parts.isNotEmpty) {
              address = parts.join(', ');
            }
          }
        } else {
          debugPrint(
            'Address lookup returned: ${response.statusCode}',
          );
        }
      } catch (error) {
        debugPrint('Address lookup error: $error');
      }

      if (!mounted) return;

      setState(() {
        _locationController.text = address;
        _latitude = position.latitude;
        _longitude = position.longitude;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location detected successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not get location: '
                '${error.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );

      debugPrint('Location error: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  // Submit the report to Cloud Firestore.
  Future<void> _submitReport() async {
    if (_descriptionController.text.trim().isEmpty ||
        _locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter the description and location.',
          ),
        ),
      );
      return;
    }

    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please log in before submitting a report.',
          ),
        ),
      );
      return;
    }

    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Create private report data.
      final reportData = {
        'reportType': widget.reportType,
        'description': _descriptionController.text.trim(),
        'location': _locationController.text.trim(),
        'latitude': _latitude,
        'longitude': _longitude,
        'status': 'Pending',
        'userId': user.uid,
        'userEmail': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      };

      // Create public report data.
      final publicReportData = {
        'reportType': widget.reportType,
        'description': _descriptionController.text.trim(),
        'location': _locationController.text.trim(),
        'latitude': _latitude,
        'longitude': _longitude,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      };

      // Create documents with the same ID.
      final reportRef = FirebaseFirestore.instance
          .collection('reports')
          .doc();

      final publicReportRef = FirebaseFirestore.instance
          .collection('publicReports')
          .doc(reportRef.id);

      // Save both documents together.
      final batch = FirebaseFirestore.instance.batch();

      batch.set(reportRef, reportData);
      batch.set(publicReportRef, publicReportData);

      await batch.commit();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your report has been submitted successfully!',
          ),
        ),
      );

      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (error) {
      debugPrint('Submit report error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not submit report: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryBurgundy,
        foregroundColor: kWhite,
        elevation: 0,
        iconTheme: const IconThemeData(color: kWhite),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Confirm Report',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: kWhite,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kSpacingM),
          child: FadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Almost Done!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kDeepBurgundy,
                  ),
                ),
                const SizedBox(height: kSpacingS),
                const Text(
                  'Add the details below to help us solve the issue.',
                  style: TextStyle(
                    fontSize: 14,
                    color: kSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: kSpacingL),

                // Report type.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(kSpacingM),
                  decoration: BoxDecoration(
                    color: kSoftPink,
                    borderRadius:
                    BorderRadius.circular(kDefaultRadius),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.assignment_outlined,
                        color: kPrimaryBurgundy,
                        size: 28,
                      ),
                      const SizedBox(width: kSpacingM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Report Type',
                              style: TextStyle(
                                fontSize: 12,
                                color: kSecondaryTextColor,
                              ),
                            ),
                            const SizedBox(height: kSpacingXS),
                            Text(
                              widget.reportType,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: kDeepBurgundy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: kSpacingL),

                // Photo section.
                const Text(
                  'Add a Photo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kDeepBurgundy,
                  ),
                ),
                const SizedBox(height: kSpacingS),

                Container(
                  width: double.infinity,
                  height: 190,
                  decoration: BoxDecoration(
                    color: kWhite,
                    borderRadius:
                    BorderRadius.circular(kDefaultRadius),
                    border: Border.all(color: kBorderColor),
                  ),
                  child: _imageBytes == null
                      ? const Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 42,
                        color: kRoseBurgundy,
                      ),
                      SizedBox(height: kSpacingS),
                      Text(
                        'Add a photo of the issue',
                        style: TextStyle(
                          color: kSecondaryTextColor,
                        ),
                      ),
                    ],
                  )
                      : ClipRRect(
                    borderRadius:
                    BorderRadius.circular(kDefaultRadius),
                    child: Image.memory(
                      _imageBytes!,
                      width: double.infinity,
                      height: 190,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(height: kSpacingM),

                // Gallery and camera buttons.
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isSubmitting
                            ? null
                            : () => _pickImage(ImageSource.gallery),
                        icon: const Icon(
                          Icons.photo_library_outlined,
                        ),
                        label: const Text('Gallery'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kPrimaryBurgundy,
                          minimumSize: const Size(
                            double.infinity,
                            kButtonHeight,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: kSpacingM),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                        _isSubmitting ? null : _openCamera,
                        icon: const Icon(
                          Icons.camera_alt_outlined,
                        ),
                        label: const Text('Camera'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryBurgundy,
                          foregroundColor: kWhite,
                          minimumSize: const Size(
                            double.infinity,
                            kButtonHeight,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: kSpacingXL),

                // Problem description.
                const Text(
                  'Problem Description',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kDeepBurgundy,
                  ),
                ),
                const SizedBox(height: kSpacingS),

                TextField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Describe the problem in detail...',
                    filled: true,
                    fillColor: kWhite,
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(kDefaultRadius),
                      borderSide:
                      const BorderSide(color: kBorderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(kDefaultRadius),
                      borderSide:
                      const BorderSide(color: kBorderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(kDefaultRadius),
                      borderSide: const BorderSide(
                        color: kPrimaryBurgundy,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: kSpacingXL),

                // Location.
                const Text(
                  'Location',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kDeepBurgundy,
                  ),
                ),
                const SizedBox(height: kSpacingS),

                TextField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    hintText: 'Enter the issue location',
                    prefixIcon: const Icon(
                      Icons.location_on_outlined,
                      color: kPrimaryBurgundy,
                    ),
                    filled: true,
                    fillColor: kWhite,
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(kDefaultRadius),
                      borderSide:
                      const BorderSide(color: kBorderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(kDefaultRadius),
                      borderSide:
                      const BorderSide(color: kBorderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(kDefaultRadius),
                      borderSide: const BorderSide(
                        color: kPrimaryBurgundy,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: kSpacingS),

                // Current location button.
                SizedBox(
                  width: double.infinity,
                  height: kButtonHeight,
                  child: OutlinedButton.icon(
                    onPressed:
                    _isGettingLocation || _isSubmitting
                        ? null
                        : _getCurrentLocation,
                    icon: _isGettingLocation
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(Icons.my_location),
                    label: Text(
                      _isGettingLocation
                          ? 'Getting Location...'
                          : 'Use My Current Location',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kPrimaryBurgundy,
                      side: const BorderSide(
                        color: kPrimaryBurgundy,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(kDefaultRadius),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: kSpacingXL),

                // Submit report.
                SizedBox(
                  width: double.infinity,
                  height: kButtonHeight,
                  child: ElevatedButton.icon(
                    onPressed:
                    _isSubmitting ? null : _submitReport,
                    icon: _isSubmitting
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: kWhite,
                      ),
                    )
                        : const Icon(Icons.send_outlined),
                    label: Text(
                      _isSubmitting
                          ? 'Submitting...'
                          : 'Submit Report',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryBurgundy,
                      foregroundColor: kWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(kDefaultRadius),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: kSpacingM),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
