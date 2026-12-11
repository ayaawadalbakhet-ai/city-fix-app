
import 'package:flutter/material.dart';

import '../constants.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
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
      padding: const EdgeInsets.all(kSpacingS),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kDefaultRadius),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: kIconSize),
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
