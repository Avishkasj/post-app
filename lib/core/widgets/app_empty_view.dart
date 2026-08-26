import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Shared empty-state placeholder - used for "no posts" and "no search
/// results" (a zero-result search is explicitly not an error).
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({super.key, required this.message, this.icon = Icons.inbox_rounded});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.line),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.secondary, fontSize: 14.5),
            ),
          ],
        ),
      ),
    );
  }
}
