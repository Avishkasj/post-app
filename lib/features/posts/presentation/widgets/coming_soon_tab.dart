import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Placeholder content for bottom-nav tabs the design reference shows
/// (Top Rate, News, Chat) that have no corresponding required feature or
/// DummyJSON endpoint. Shown as an honest, explicit "coming soon" state -
/// matching the spec's own sanctioned pattern for "Register" - rather than
/// silently doing nothing (a dead tab) or fabricating content for a
/// feature that doesn't exist.
class ComingSoonTab extends StatelessWidget {
  const ComingSoonTab({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.onSurface),
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 48, color: AppColors.line),
                  const SizedBox(height: 16),
                  Text('$title is coming soon.', style: const TextStyle(color: AppColors.secondary, fontSize: 14.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
