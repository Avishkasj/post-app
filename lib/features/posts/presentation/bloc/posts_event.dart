import 'package:equatable/equatable.dart';

sealed class PostsEvent extends Equatable {
  const PostsEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched once when the dashboard first opens.
class PostsInitialRequested extends PostsEvent {
  const PostsInitialRequested();
}

/// Dispatched on every keystroke in the search bar. The Bloc itself is
/// responsible for debouncing - the widget does not throttle at all, so
/// this can be wired directly to `onChanged`.
class PostsSearchQueryChanged extends PostsEvent {
  const PostsSearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Dispatched when the list is scrolled near its end.
class PostsNextPageRequested extends PostsEvent {
  const PostsNextPageRequested();
}

/// Dispatched by `RefreshIndicator`.
class PostsRefreshRequested extends PostsEvent {
  const PostsRefreshRequested();
}
