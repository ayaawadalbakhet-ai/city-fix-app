
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';


import '../constants.dart';
import '../widgets/app_animations.dart';

class CityInsightsScreen extends StatelessWidget {
  static const String id = 'city_insights_screen';

  const CityInsightsScreen({super.key});

  Color _categoryColor(String category) {
    switch (category) {
      case 'Waste':
        return kGold;
      case 'Electricity':
        return kRed;
      case 'Road Issues':
        return const Color(0xFF64748B);
      case 'Public Property':
        return kPrimaryBurgundy;
      default:
        return kRoseBurgundy;
    }
  }

  @override
  Widget build(BuildContext context) {


    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('publicReports')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('City Insights error: ${snapshot.error}');

          return Scaffold(
            appBar: AppBar(
              title: const Text('City Insights'),
              backgroundColor: kPrimaryBurgundy,
              foregroundColor: kWhite,
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(kSpacingL),
                child: Text(
                  'Error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: kPrimaryBurgundy,
              iconTheme: const IconThemeData(color: kWhite),
              title: const Text(
                'City Insights',
                style: TextStyle(color: kWhite),
              ),
            ),
            body: const Center(
              child: SoftLoader(),
            ),
          );
        }

        final reports = snapshot.data?.docs
            .map((doc) => doc.data())
            .toList() ??
            <Map<String, dynamic>>[];

        final int total = reports.length;

        final int pending = reports
            .where((report) => report['status'] == 'Pending')
            .length;

        final int inProgress = reports
            .where((report) => report['status'] == 'In Progress')
            .length;

        final int resolved = reports
            .where((report) => report['status'] == 'Resolved')
            .length;

        final Map<String, int> categoryCounts = {};

        for (final report in reports) {
          final String category =
              report['reportType']?.toString() ?? 'Other';

          categoryCounts[category] =
              (categoryCounts[category] ?? 0) + 1;
        }

        final categories = categoryCounts.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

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
              'City Insights',
              style: TextStyle(
                color: kWhite,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: false,
          ),
          body: FadeSlideIn(
            child: ListView(
            padding: const EdgeInsets.all(kSpacingM),
            children: [
              const Text(
                'City Overview',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: kDeepBurgundy,
                ),
              ),
              const SizedBox(height: kSpacingS),
              const Text(
                'Understand city problems and track their progress.',
                style: TextStyle(color: kSecondaryTextColor),
              ),
              const SizedBox(height: kSpacingL),

              // Summary Cards
              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _summaryCard(
                      'Total Reports',
                      total,
                      Icons.description_outlined,
                      kPrimaryBurgundy,
                    ),
                  ),
                  const SizedBox(width: kSpacingS),
                  Expanded(
                    child: _summaryCard(
                      'Pending',
                      pending,
                      Icons.hourglass_empty,
                      kRed,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: kSpacingS),

              Row(
                children: [
                  Expanded(
                    child: _summaryCard(
                      'In Progress',
                      inProgress,
                      Icons.access_time,
                      kGold,
                    ),
                  ),
                  const SizedBox(width: kSpacingS),
                  Expanded(
                    child: _summaryCard(
                      'Resolved',
                      resolved,
                      Icons.check_circle_outline,
                      kRoseBurgundy,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: kSpacingXL),

              // Reports by Status
              _sectionTitle('Reports by Status'),
              const SizedBox(height: kSpacingM),

              _chartCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 210,
                      child: total == 0
                          ? const Center(
                        child: Text(
                          'No reports available yet.',
                          style: TextStyle(
                            color: kSecondaryTextColor,
                          ),
                        ),
                      )
                          : PieChart(
                        PieChartData(
                          centerSpaceRadius: 48,
                          sectionsSpace: 4,
                          sections: [
                            if (resolved > 0)
                              PieChartSectionData(
                                value: resolved.toDouble(),
                                color: kPrimaryBurgundy,
                                title: '$resolved',
                                radius: 55,
                                titleStyle: const TextStyle(
                                  color: kWhite,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            if (inProgress > 0)
                              PieChartSectionData(
                                value: inProgress.toDouble(),
                                color: kGold,
                                title: '$inProgress',
                                radius: 55,
                                titleStyle: const TextStyle(
                                  color: kWhite,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            if (pending > 0)
                              PieChartSectionData(
                                value: pending.toDouble(),
                                color: kRed,
                                title: '$pending',
                                radius: 55,
                                titleStyle: const TextStyle(
                                  color: kWhite,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: kSpacingM),
                    _legendItem('Resolved', kPrimaryBurgundy, resolved),
                    _legendItem('In Progress', kGold, inProgress),
                    _legendItem('Pending', kRed, pending),
                  ],
                ),
              ),

              const SizedBox(height: kSpacingXL),

              // Reports by Category
              _sectionTitle('Reports by Category'),
              const SizedBox(height: kSpacingS),
              const Text(
                'Compare the most reported city problems.',
                style: TextStyle(color: kSecondaryTextColor),
              ),
              const SizedBox(height: kSpacingM),

              _chartCard(
                child: categories.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.all(kSpacingL),
                  child: Center(
                    child: Text('No category data available.'),
                  ),
                )
                    : SizedBox(
                  height: 280,
                  child: BarChart(
                    BarChartData(
                      maxY: (categories
                          .map((item) => item.value)
                          .reduce(
                            (a, b) => a > b ? a : b,
                      ) +
                          1)
                          .toDouble(),
                      minY: 0,
                      alignment: BarChartAlignment.spaceAround,
                      gridData: const FlGridData(
                        show: true,
                        drawVerticalLine: false,
                      ),
                      borderData: FlBorderData(show: false),
                      barTouchData: BarTouchData(
                        enabled: true,
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: false,
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: false,
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 1,
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 48,
                            getTitlesWidget: (value, meta) {
                              final int index = value.toInt();

                              if (index < 0 ||
                                  index >= categories.length) {
                                return const SizedBox.shrink();
                              }

                              final String label =
                                  categories[index].key;

                              String shortLabel;

                              switch (label) {
                                case 'Public Property':
                                  shortLabel = 'Property';
                                  break;
                                case 'Road Issues':
                                  shortLabel = 'Roads';
                                  break;
                                default:
                                  shortLabel = label;
                              }

                              return SideTitleWidget(
                                meta: meta,
                                space: 8,
                                child: Text(
                                  shortLabel,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: kSecondaryTextColor,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(
                        categories.length,
                            (index) {
                          final item = categories[index];

                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: item.value.toDouble(),
                                color: _categoryColor(item.key),
                                width: 30,
                                borderRadius:
                                const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: kSpacingXL),

              // Category Details
              _sectionTitle('Category Details'),
              const SizedBox(height: kSpacingM),

              if (categories.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(kSpacingM),
                  child: Center(
                    child: Text(
                      'No reports available yet.',
                      style: TextStyle(
                        color: kSecondaryTextColor,
                      ),
                    ),
                  ),
                ),

              ...categories.map((item) {
                final Color color = _categoryColor(item.key);

                return Container(
                  margin: const EdgeInsets.only(bottom: kSpacingS),
                  padding: const EdgeInsets.all(kSpacingM),
                  decoration: BoxDecoration(
                    color: kWhite,
                    borderRadius: BorderRadius.circular(kDefaultRadius),
                    border: Border.all(color: kBorderColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: kSpacingM),
                      Expanded(
                        child: Text(
                          item.key,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: kDeepBurgundy,
                          ),
                        ),
                      ),
                      Text(
                        '${item.value}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
          )
        );
      },
    );
  }

  Widget _summaryCard(
      String title,
      int value,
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
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: kSpacingM),
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: kSpacingXS),
          Text(
            title,
            style: const TextStyle(
              color: kSecondaryTextColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: kDeepBurgundy,
      ),
    );
  }

  Widget _chartCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(kSpacingM),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kDefaultRadius),
        border: Border.all(color: kBorderColor),
      ),
      child: child,
    );
  }

  Widget _legendItem(String title, Color color, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: kSpacingS),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: kSpacingS),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: kTextColor),
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: kDeepBurgundy,
            ),
          ),
        ],
      ),
    );
  }
}
