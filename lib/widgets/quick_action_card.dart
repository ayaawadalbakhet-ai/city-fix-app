
import 'package:flutter/material.dart';

import '../constants.dart';

class QuickActionCard extends StatelessWidget {
  const QuickActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.actionLabel,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(kDefaultRadius),
      child: Container(
        padding: const EdgeInsets.all(kSpacingM),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(kDefaultRadius),
          border: Border.all(color: kBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                size: 26,
              ),
            ),
            const SizedBox(height: kSpacingM),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: kDeepBurgundy,
              ),
            ),
            const SizedBox(height: kSpacingS),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: kSecondaryTextColor,
                height: 1.4,
              ),
            ),
            const SizedBox(height: kSpacingM),
            Row(
              children: [
                Expanded(
                  child: Text(
                    actionLabel,
                    style: const TextStyle(
                      color: kPrimaryBurgundy,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: kPrimaryBurgundy,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
