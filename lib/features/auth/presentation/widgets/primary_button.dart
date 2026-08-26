import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// A full-width primary action button with a built-in loading spinner
/// state, used for "Login" and any other primary CTA.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.white),
            )
          : Text(label),
    );
  }
}
