import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../domain/entities/post.dart';
import '../bloc/post_detail/post_detail_bloc.dart';
import '../bloc/posts_bloc.dart';
import '../bloc/posts_event.dart';
import '../bloc/posts_state.dart';
import '../widgets/coming_soon_tab.dart';
import '../widgets/featured_post_card.dart';
import '../widgets/post_list_item.dart';
import '../widgets/post_search_bar.dart';
import 'post_detail_page.dart';

/// The app's main authenticated shell: a persistent bottom navigation bar
/// (Home / Top Rate / News / Chat / Profile) matching every mock in
/// `uis/`, with the posts dashboard as the Home tab. [PostsBloc] is
/// created once here so switching tabs never re-triggers a fetch.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  void _goToTab(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PostsBloc>()..add(const PostsInitialRequested()),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            _HomeTab(onAvatarTap: () => _goToTab(4)),
            const ComingSoonTab(title: 'Top Rate', icon: Icons.star_outline_rounded),
            const ComingSoonTab(title: 'News', icon: Icons.article_outlined),
            const ComingSoonTab(title: 'Chat', icon: Icons.chat_bubble_outline_rounded),
            ProfilePage(onBack: () => _goToTab(0)),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _goToTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.secondary,
          selectedLabelStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 11.5),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.star_rounded), label: 'Top Rate'),
            BottomNavigationBarItem(icon: Icon(Icons.article_rounded), label: 'News'),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_rounded), label: 'Chat'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab({required this.onAvatarTap});

  final VoidCallback onAvatarTap;

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _recentPostsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      context.read<PostsBloc>().add(const PostsNextPageRequested());
    }
  }

  void _openPostDetail(Post post) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => sl<PostDetailBloc>(),
          child: PostDetailPage(postId: post.id),
        ),
      ),
    );
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
  }

  void _scrollToRecentPosts() {
    final context = _recentPostsKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(context, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocListener<PostsBloc, PostsState>(
        listenWhen: (previous, current) =>
            current.transientFailure != null && current.transientFailure != previous.transientFailure,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.transientFailure!.message),
                backgroundColor: AppColors.critical,
              ),
            );
        },
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            context.read<PostsBloc>().add(const PostsRefreshRequested());
            await context.read<PostsBloc>().stream.firstWhere((state) => !state.isRefreshing);
          },
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: _Header(onAvatarTap: widget.onAvatarTap),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: PostSearchBar(
                    controller: _searchController,
                    onChanged: (value) => context.read<PostsBloc>().add(PostsSearchQueryChanged(value)),
                    onClear: () {
                      _searchController.clear();
                      context.read<PostsBloc>().add(const PostsSearchQueryChanged(''));
                    },
                  ),
                ),
              ),
              BlocBuilder<PostsBloc, PostsState>(
                builder: (context, state) => _buildBody(context, state),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PostsState state) {
    switch (state.status) {
      case PostsStatus.initial:
      case PostsStatus.loading:
        return const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        );
      case PostsStatus.failure:
        return SliverFillRemaining(
          hasScrollBody: false,
          child: AppErrorView(
            message: state.failure?.message ?? 'Something went wrong.',
            onRetry: () => context.read<PostsBloc>().add(const PostsInitialRequested()),
          ),
        );
      case PostsStatus.empty:
        return SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyView(
            message: state.isSearching
                ? 'No posts match "${state.query}".'
                : 'There are no posts to show right now.',
            icon: state.isSearching ? Icons.search_off_rounded : Icons.inbox_rounded,
          ),
        );
      case PostsStatus.success:
        return SliverMainAxisGroup(
          slivers: [
            // "Featured Posts" mirrors the mock's horizontal strip, using
            // the top-liked posts already loaded in the default feed - it
            // is hidden while searching, since "featured" doesn't apply to
            // a filtered result set.
            if (!state.isSearching && state.posts.isNotEmpty)
              SliverToBoxAdapter(
                child: _FeaturedSection(
                  posts: state.posts,
                  onTap: _openPostDetail,
                  onViewAllTap: _scrollToRecentPosts,
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              sliver: SliverToBoxAdapter(
                child: KeyedSubtree(
                  key: _recentPostsKey,
                  child: _SectionHeader(title: 'Recent Posts', onViewAllTap: _scrollToTop),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: state.posts.length + (state.hasReachedMax ? 0 : 1),
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index >= state.posts.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                    );
                  }
                  final post = state.posts[index];
                  return PostListItem(post: post, onTap: () => _openPostDetail(post));
                },
              ),
            ),
          ],
        );
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAvatarTap});

  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.session.user : null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Good Morning!',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.onSurface),
        ),
        GestureDetector(
          onTap: onAvatarTap,
          child: CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primary,
            child: Text(
              user?.initials ?? '?',
              style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeaturedSection extends StatelessWidget {
  const _FeaturedSection({required this.posts, required this.onTap, required this.onViewAllTap});

  final List<Post> posts;
  final ValueChanged<Post> onTap;

  /// "View All" scrolls down to the Recent Posts list below rather than
  /// opening an arbitrary single post - "all posts" is genuinely what's in
  /// that list, so this is a real destination, not a fake tap target.
  final VoidCallback onViewAllTap;

  @override
  Widget build(BuildContext context) {
    final featured = [...posts]..sort((a, b) => b.likes.compareTo(a.likes));
    final top = featured.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: _SectionHeader(title: 'Featured Posts', onViewAllTap: onViewAllTap),
        ),
        SizedBox(
          height: 232,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: top.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final post = top[index];
              return FeaturedPostCard(post: post, onTap: () => onTap(post));
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onViewAllTap});

  final String title;
  final VoidCallback onViewAllTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
        GestureDetector(
          onTap: onViewAllTap,
          child: const Text(
            'View All',
            style: TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
