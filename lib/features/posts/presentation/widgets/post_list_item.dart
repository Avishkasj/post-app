import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/post.dart';

/// A single row in the posts list, styled after the "Recent Posts" cards
/// in the design reference (`uis/home.png`): a neutral-gray avatar next to
/// a bold name, a bold title, a body preview, and a stat row.
///
/// DummyJSON posts don't include an author name/avatar/comment-count/
/// timestamp, so rather than fabricate that data this shows what the API
/// actually provides - the owning user's id (styled the same bold/dark way
/// the mock styles its author name) and the post's real engagement numbers
/// (likes, views).
class PostListItem extends StatelessWidget {
  const PostListItem({super.key, required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.surface,
                  child: Text(
                    'U${post.userId}',
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'User ${post.userId}',
                  style: const TextStyle(color: AppColors.onSurface, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              post.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.onSurface, height: 1.3),
            ),
            const SizedBox(height: 6),
            Text(
              post.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13.5, color: AppColors.secondary, height: 1.35),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.favorite, size: 16, color: AppColors.critical),
                const SizedBox(width: 4),
                Text('${post.likes}', style: const TextStyle(color: AppColors.secondary, fontSize: 12.5)),
                const SizedBox(width: 16),
                const Icon(Icons.remove_red_eye_outlined, size: 16, color: AppColors.secondary),
                const SizedBox(width: 4),
                Text('${post.views}', style: const TextStyle(color: AppColors.secondary, fontSize: 12.5)),
                if (post.tags.isNotEmpty) ...[
                  const Spacer(),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '#${post.tags.first}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.primary, fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
