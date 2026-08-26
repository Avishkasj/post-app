import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/post.dart';

/// A horizontal "Featured Posts" card, matching `uis/home.png`'s featured
/// strip (a solid-color image block, a title, and an author/likes row).
/// DummyJSON posts have no cover image, so a solid green block with a book
/// icon stands in for one - everything else (title, likes, user id) is
/// real data, just curated client-side (top-liked posts from the
/// already-loaded feed) rather than a fabricated "featured" flag.
class FeaturedPostCard extends StatelessWidget {
  const FeaturedPostCard({super.key, required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 200,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 132,
              width: double.infinity,
              color: AppColors.primary,
              alignment: Alignment.center,
              child: const Icon(Icons.menu_book_rounded, color: AppColors.white, size: 32),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.onSurface, height: 1.3),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.person, size: 13, color: AppColors.secondary),
                      const SizedBox(width: 3),
                      Text('User ${post.userId}', style: const TextStyle(fontSize: 11.5, color: AppColors.secondary)),
                      const Spacer(),
                      const Icon(Icons.favorite, size: 13, color: AppColors.critical),
                      const SizedBox(width: 3),
                      Text('${post.likes}', style: const TextStyle(fontSize: 11.5, color: AppColors.secondary)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
