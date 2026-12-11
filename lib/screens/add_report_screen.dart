
import 'package:flutter/material.dart';
import '../constants.dart';
import '../widgets/app_animations.dart';
import 'confirm_report_screen.dart';

class AddReportScreen extends StatelessWidget {
  static const String id = 'add_report_screen';

  const AddReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryBurgundy,
        foregroundColor: kWhite,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: kWhite,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Report an Issue',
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
              const FadeSlideIn(
                child: Text(
                  'Help Us Improve Your City',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kDeepBurgundy,
                  ),
                ),
              ),

              const SizedBox(height: kSpacingS),

              const FadeSlideIn(
                delay: Duration(milliseconds: 100),
                child: Text(
                  'Choose the type of issue you want to report.',
                  style: TextStyle(
                    fontSize: 14,
                    color: kSecondaryTextColor,
                  ),
                ),
              ),

              const SizedBox(height: kSpacingL),

              Row(
                children: [
                  Expanded(
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 150),
                      child: _ReportTypeCard(
                        title: 'Waste',
                        subtitle: 'Garbage and litter',
                        icon: Icons.delete_outline,
                        onTap: () {
                          _openConfirmation(context, 'Waste');
                        },
                      ),
                    ),
                  ),

                  const SizedBox(width: kSpacingM),

                  Expanded(
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 250),
                      child: _ReportTypeCard(
                        title: 'Electricity',
                        subtitle: 'Power problems',
                        icon: Icons.electrical_services,
                        onTap: () {
                          _openConfirmation(context, 'Electricity');
                        },
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: kSpacingM),

              Row(
                children: [
                  Expanded(
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 350),
                      child: _ReportTypeCard(
                        title: 'Public Property',
                        subtitle: 'Damage and vandalism',
                        icon: Icons.account_balance_outlined,
                        onTap: () {
                          _openConfirmation(
                            context,
                            'Public Property Damage',
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(width: kSpacingM),

                  Expanded(
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 450),
                      child: _ReportTypeCard(
                        title: 'Road Issues',
                        subtitle: 'Potholes and road damage',
                        icon: Icons.add_road,
                        onTap: () {
                          _openConfirmation(context, 'Road Issues');
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openConfirmation(
      BuildContext context,
      String reportType,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConfirmReportScreen(
          reportType: reportType,
        ),
      ),
    );
  }
}

class _ReportTypeCard extends StatelessWidget {
  const _ReportTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(kDefaultRadius),
        child: Container(
          height: 175,
          padding: const EdgeInsets.all(kSpacingM),
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(kDefaultRadius),
            border: Border.all(color: kBorderColor),
            boxShadow: [
              BoxShadow(
                color: kPrimaryBurgundy.withAlpha(18),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(kSpacingS),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      kSoftPink,
                      kBorderColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: kPrimaryBurgundy,
                  size: 28,
                ),
              ),

              const SizedBox(height: kSpacingM),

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
      ),
    );
  }
}
