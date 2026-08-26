import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// The dashboard's search field. Purely presentational - every keystroke
/// is forwarded to [onChanged] and it is [PostsBloc] that owns debouncing
/// and deciding when to actually hit the network.
class PostSearchBar extends StatelessWidget {
  const PostSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search posts ...',
        prefixIcon: const Icon(Icons.search, color: AppColors.secondary),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              icon: const Icon(Icons.close, color: AppColors.secondary, size: 20),
              onPressed: onClear,
            );
          },
        ),
      ),
    );
  }
}
