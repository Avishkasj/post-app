import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../domain/entities/post.dart';
import '../bloc/post_detail/post_detail_bloc.dart';
import '../bloc/post_detail/post_detail_event.dart';
import '../bloc/post_detail/post_detail_state.dart';

/// Displays a single post fetched via `GET /posts/{id}`. All API access
/// happens through [PostDetailBloc]; this widget only renders states.
class PostDetailPage extends StatefulWidget {
  const PostDetailPage({super.key, required this.postId});

  final int postId;

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<PostDetailBloc>().add(PostDetailRequested(widget.postId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(title: const Text('Post')),
      body: SafeArea(
        child: BlocBuilder<PostDetailBloc, PostDetailState>(
          builder: (context, state) {
            return switch (state) {
              PostDetailInitial() || PostDetailLoading() =>
                const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              PostDetailError(:final failure) => AppErrorView(
                  message: failure.message,
                  onRetry: () => context.read<PostDetailBloc>().add(PostDetailRequested(widget.postId)),
                ),
              PostDetailSuccess(:final post) => _PostDetailContent(post: post),
            };
          },
        ),
      ),
    );
  }
}

class _PostDetailContent extends StatelessWidget {
  const _PostDetailContent({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                child: Text(
                  'U${post.userId}',
                  style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
              const SizedBox(width: 12),
              Text('User ${post.userId}', style: const TextStyle(color: AppColors.secondary, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            post.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.onSurface, height: 1.3),
          ),
          const SizedBox(height: 16),
          Text(
            post.body,
            style: const TextStyle(fontSize: 15, color: AppColors.onSurface, height: 1.6),
          ),
          const SizedBox(height: 24),
          if (post.tags.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: post.tags
                  .map(
                    (tag) => Chip(
                      label: Text('#$tag'),
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.line),
                      labelStyle: const TextStyle(color: AppColors.secondary, fontSize: 12.5),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatChip(icon: Icons.favorite, label: '${post.likes} likes', color: AppColors.critical),
              const SizedBox(width: 20),
              _StatChip(icon: Icons.thumb_down_alt_outlined, label: '${post.dislikes} dislikes', color: AppColors.secondary),
              const SizedBox(width: 20),
              _StatChip(icon: Icons.remove_red_eye_outlined, label: '${post.views} views', color: AppColors.secondary),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppColors.secondary, fontSize: 13)),
      ],
    );
  }
}
