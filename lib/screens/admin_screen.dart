
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants.dart';
import 'map_screen.dart';
import 'city_insights_screen.dart';
import 'login_screen.dart';
import '../widgets/app_animations.dart';

class AdminScreen extends StatefulWidget {
  static const String id = 'admin_screen';
  static const String adminUid = '0bByKtX3RqTG0C8mF0JbPfaa6tC2';

  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  String _selectedStatus = 'All';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.uid != AdminScreen.adminUid) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: kPrimaryBurgundy,
          foregroundColor: kWhite,
          title: const Text('Admin Dashboard'),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(kSpacingL),
            child: Text(
              'Access denied. Admin account required.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kRed, fontSize: 16),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kPrimaryBurgundy,
        foregroundColor: kWhite,
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('reports')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(kSpacingL),
                child: Text(
                  'Could not load reports. Check Firestore permissions.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kRed),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: kPrimaryBurgundy),
            );
          }

          final documents = snapshot.data?.docs.toList() ?? [];

          documents.sort((a, b) {
            final aDate = a.data()['createdAt'];
            final bDate = b.data()['createdAt'];

            final aTime = aDate is Timestamp
                ? aDate.millisecondsSinceEpoch
                : 0;
            final bTime = bDate is Timestamp
                ? bDate.millisecondsSinceEpoch
                : 0;

            return bTime.compareTo(aTime);
          });

          final pending = documents
              .where((d) => d.data()['status'] == 'Pending')
              .length;

          final inProgress = documents
              .where((d) => d.data()['status'] == 'In Progress')
              .length;

          final resolved = documents
              .where((d) => d.data()['status'] == 'Resolved')
              .length;

          final filteredDocuments = _selectedStatus == 'All'
              ? documents
              : documents
              .where(
                (d) => d.data()['status'] == _selectedStatus,
          )
              .toList();

          return FadeIn(
            child: ListView(
            padding: const EdgeInsets.all(kSpacingM),
            children: [
              _buildWelcomeCard(user.displayName ?? 'Admin'),

              const SizedBox(height: kSpacingL),

              const Text(
                'Reports Overview',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kDeepBurgundy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Manage and track all city reports.',
                style: TextStyle(color: kSecondaryTextColor),
              ),

              const SizedBox(height: kSpacingM),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: kSpacingS,
                mainAxisSpacing: kSpacingS,
                childAspectRatio: 1.45,
                children: [
                  _buildSummaryCard(
                    'Total Reports',
                    documents.length,
                    Icons.description_outlined,
                    kPrimaryBurgundy,
                  ),
                  _buildSummaryCard(
                    'Pending',
                    pending,
                    Icons.hourglass_empty,
                    kRed,
                  ),
                  _buildSummaryCard(
                    'In Progress',
                    inProgress,
                    Icons.autorenew,
                    kGold,
                  ),
                  _buildSummaryCard(
                    'Resolved',
                    resolved,
                    Icons.check_circle_outline,
                    kRoseBurgundy,
                  ),
                ],
              ),

              const SizedBox(height: kSpacingL),

              const Text(
                'Quick Access',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kDeepBurgundy,
                ),
              ),
              const SizedBox(height: kSpacingS),

              _buildQuickAction(
                title: 'Reports Map',
                subtitle: 'View report locations',
                icon: Icons.map_outlined,
                onTap: () {
                  Navigator.pushNamed(context, MapScreen.id);
                },
              ),
              _buildQuickAction(
                title: 'City Insights',
                subtitle: 'Explore city report statistics',
                icon: Icons.bar_chart,
                onTap: () {
                  Navigator.pushNamed(context, CityInsightsScreen.id);
                },
              ),

              const SizedBox(height: kSpacingL),

              const Text(
                'All Reports',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kDeepBurgundy,
                ),
              ),
              const SizedBox(height: kSpacingS),

              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Filter by status',
                  filled: true,
                  fillColor: kWhite,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'All',
                    child: Text('All Reports'),
                  ),
                  DropdownMenuItem(
                    value: 'Pending',
                    child: Text('Pending'),
                  ),
                  DropdownMenuItem(
                    value: 'In Progress',
                    child: Text('In Progress'),
                  ),
                  DropdownMenuItem(
                    value: 'Resolved',
                    child: Text('Resolved'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedStatus = value;
                    });
                  }
                },
              ),

              const SizedBox(height: kSpacingM),

              if (filteredDocuments.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(kSpacingL),
                  child: Center(
                    child: Text('No reports found for this filter.'),
                  ),
                ),

              ...filteredDocuments.map(
                    (document) => _buildReportCard(context, document),
              ),

              const SizedBox(height: kSpacingM),
            ],
          ),
          );
        },
      ),
    );
  }

  Widget _buildWelcomeCard(String name) {
    return Container(
      padding: const EdgeInsets.all(kSpacingM),
      decoration: BoxDecoration(
        color: kPrimaryBurgundy,
        borderRadius: BorderRadius.circular(kDefaultRadius),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: kWhite,
            child: Icon(
              Icons.admin_panel_settings,
              color: kPrimaryBurgundy,
              size: 30,
            ),
          ),
          const SizedBox(width: kSpacingM),
          Expanded(
            child: Text(
              'Welcome, $name!',
              style: const TextStyle(
                color: kWhite,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
      String title,
      int count,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(kSpacingM),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kDefaultRadius),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 27),
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: kTextColor,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      color: kWhite,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: kSpacingS),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
        side: const BorderSide(color: kBorderColor),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: kSoftPink,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: kPrimaryBurgundy),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: kDeepBurgundy,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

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

  Color _getReportColor(String category) {
    switch (category.toLowerCase()) {
      case 'waste':
        return kGold;
      case 'electricity':
        return kRed;
      case 'road issues':
        return kPrimaryBurgundy;
      case 'public property':
      case 'public property damage':
        return kDeepBurgundy;
      default:
        return kRoseBurgundy;
    }
  }

  String _formatDate(dynamic value) {
    if (value is! Timestamp) return 'Date unavailable';

    final date = value.toDate();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/${date.year} - $hour:$minute';
  }

  Widget _buildReportCard(
      BuildContext context,
      QueryDocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final report = document.data();

    final category = report['reportType'] as String? ?? 'Other';
    final description = report['description'] as String? ?? 'No description';
    final location = report['location'] as String? ?? 'Location unavailable';
    final status = report['status'] as String? ?? 'Pending';
    final date = _formatDate(report['createdAt']);

    final color = _getReportColor(category);

    final statusColor = status == 'Resolved'
        ? kPrimaryBurgundy
        : status == 'In Progress'
        ? kGold
        : kRed;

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
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_getReportIcon(category), color: color),
              ),
              const SizedBox(width: kSpacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: kDeepBurgundy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Report ID: ${document.id}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: kSecondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatus(status, statusColor),
            ],
          ),
          const SizedBox(height: kSpacingM),
          Text(
            description,
            style: const TextStyle(fontSize: 14, color: kTextColor),
          ),
          const SizedBox(height: kSpacingS),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: kSecondaryTextColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  location,
                  style: const TextStyle(
                    fontSize: 13,
                    color: kSecondaryTextColor,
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
                size: 16,
                color: kSecondaryTextColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: kSecondaryTextColor,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: kSpacingL),
          const Text(
            'Update Status',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: kDeepBurgundy,
            ),
          ),
          const SizedBox(height: kSpacingS),
          DropdownButtonFormField<String>(
            initialValue: status,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: kBackgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Pending',
                child: Text('Pending'),
              ),
              DropdownMenuItem(
                value: 'In Progress',
                child: Text('In Progress'),
              ),
              DropdownMenuItem(
                value: 'Resolved',
                child: Text('Resolved'),
              ),
            ],
            onChanged: (newStatus) {
              if (newStatus != null && newStatus != status) {
                _updateReportStatus(
                  context,
                  document,
                  newStatus,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _updateReportStatus(
      BuildContext context,
      QueryDocumentSnapshot<Map<String, dynamic>> document,
      String newStatus,
      ) async {
    try {
      final publicReportRef = FirebaseFirestore.instance
          .collection('publicReports')
          .doc(document.id);

      // Check if the public report exists.
      final publicReport = await publicReportRef.get();

      if (!publicReport.exists) {
        throw Exception(
          'Public report does not exist in publicReports.',
        );
      }

      final batch = FirebaseFirestore.instance.batch();

      // Update the private report.
      batch.update(document.reference, {
        'status': newStatus,
      });

      // Update only the status in the public report.
      batch.update(publicReportRef, {
        'status': newStatus,
      });

      await batch.commit();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Report status updated to $newStatus'),
          backgroundColor: kPrimaryBurgundy,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update status: $error'),
          backgroundColor: kRed,
        ),
      );
    }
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
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log Out'),
          content: const Text(
            'Are you sure you want to log out of your admin account?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: kRed,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.of(context).pushNamed(
      LoginScreen.id,
    );
  }
}
