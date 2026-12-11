
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants.dart';
import 'home_screen.dart';
import '../widgets/app_animations.dart';

class MyReportsScreen extends StatelessWidget {
  static const String id = 'my_reports_screen';

  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('My Reports'),
          backgroundColor: kPrimaryBurgundy,
          foregroundColor: kWhite,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                Navigator.pushReplacementNamed(
                  context,
                  HomeScreen.id,
                );
              }
            },
          ),
        ),
        body: const Center(
          child: Text('Please log in to view your reports.'),
        ),
      );
    }

    final reportsQuery = FirebaseFirestore.instance
        .collection('reports')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Reports',
          style: TextStyle(
            color: kWhite,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: kPrimaryBurgundy,
        foregroundColor: kWhite,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(
                context,
                HomeScreen.id,
              );
            }
          },
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: reportsQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(kSpacingL),
                child: Text(
                  'Could not load your reports. Please try again.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: kPrimaryBurgundy,
              ),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          // Count only this user's pending reports.
          final pendingReports = documents.where((document) {
            return document.data()['status'] == 'Pending';
          }).length;

          return FadeIn(
            child: ListView(
            padding: const EdgeInsets.all(kSpacingM),
            children: [
              const Text(
                'Track your submitted reports',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kDeepBurgundy,
                ),
              ),
              const SizedBox(height: kSpacingS),

              Text(
                '${documents.length} reports submitted',
                style: const TextStyle(
                  color: kSecondaryTextColor,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: kSpacingM),

              // Pending Summary Card
              Container(
                padding: const EdgeInsets.all(kSpacingM),
                decoration: BoxDecoration(
                  color: kWhite,
                  borderRadius: BorderRadius.circular(kDefaultRadius),
                  border: Border.all(color: kBorderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(kSpacingM),
                      decoration: BoxDecoration(
                        color: kRed.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.hourglass_empty,
                        color: kRed,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: kSpacingM),
                    const Expanded(
                      child: Text(
                        'Pending Reports',
                        style: TextStyle(
                          color: kDeepBurgundy,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '$pendingReports',
                      style: const TextStyle(
                        color: kRed,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: kSpacingL),

              if (documents.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(kSpacingL),
                    child: Text(
                      'You have not submitted any reports yet.',
                      style: TextStyle(
                        color: kSecondaryTextColor,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

              ...documents.asMap().entries.map((entry) {
                final document = entry.value;
                final report = document.data();

                final type =
                    report['reportType']?.toString() ?? 'Other';
                final description =
                    report['description']?.toString() ?? '';
                final location =
                    report['location']?.toString() ?? 'Not specified';
                final status =
                    report['status']?.toString() ?? 'Pending';

                final createdAt = report['createdAt'];
                final date = createdAt is Timestamp
                    ? _formatDate(createdAt.toDate())
                    : 'Date unavailable';

                return FadeSlideIn(
                  delay: Duration(
                    milliseconds: 40 * (entry.key.clamp(0, 10)),
                  ),
                  child: _buildReportCard(
                  context,
                  title: type,
                  description: description,
                  location: location,
                  status: status,
                  date: date,
                ),
                );
              }),
            ],
            )
          );
        },
      ),
    );
  }

  // Get the icon according to the report type.
  IconData _getReportIcon(String category) {
    switch (category.toLowerCase()) {
      case 'waste':
        return Icons.delete_outline;

      case 'electricity':
        return Icons.electrical_services;

      case 'road issues':
        return Icons.add_road;

      case 'public property':
      case 'public property damage':
        return Icons.account_balance_outlined;

      default:
        return Icons.report_problem_outlined;
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Widget _buildReportCard(
      BuildContext context, {
        required String title,
        required String description,
        required String location,
        required String status,
        required String date,
      }) {
    Color statusColor;

    if (status == 'Resolved') {
      statusColor = kPrimaryBurgundy;
    } else if (status == 'In Progress') {
      statusColor = kGold;
    } else {
      statusColor = kRed;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: kSpacingM),
      padding: const EdgeInsets.all(kSpacingM),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kDefaultRadius),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _getReportIcon(title),
                color: kPrimaryBurgundy,
                size: 30,
              ),
              const SizedBox(width: kSpacingM),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kDeepBurgundy,
                  ),
                ),
              ),
              _buildStatus(status, statusColor),
            ],
          ),
          const SizedBox(height: kSpacingM),
          Text(
            description.isEmpty ? 'No description' : description,
            style: const TextStyle(
              color: kTextColor,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: kSpacingM),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: kSecondaryTextColor,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  location,
                  style: const TextStyle(
                    color: kSecondaryTextColor,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: kSpacingS),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                color: kSecondaryTextColor,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                date,
                style: const TextStyle(
                  color: kSecondaryTextColor,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  _showReportDetails(
                    context,
                    title: title,
                    description: description,
                    location: location,
                    status: status,
                    date: date,
                  );
                },
                child: const Text(
                  'View Details',
                  style: TextStyle(
                    color: kPrimaryBurgundy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatus(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showReportDetails(
      BuildContext context, {
        required String title,
        required String description,
        required String location,
        required String status,
        required String date,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(kSpacingL),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: kDeepBurgundy,
                  ),
                ),
                const SizedBox(height: kSpacingM),
                Text('Description: $description'),
                const SizedBox(height: kSpacingS),
                Text('Location: $location'),
                const SizedBox(height: kSpacingS),
                Text('Date: $date'),
                const SizedBox(height: kSpacingS),
                Text('Status: $status'),
                const SizedBox(height: kSpacingL),
                SizedBox(
                  width: double.infinity,
                  height: kButtonHeight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryBurgundy,
                      foregroundColor: kWhite,
                    ),
                    onPressed: () => Navigator.pop(context),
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
}
