/// Centralized definition of every DummyJSON path this app calls.
///
/// Keeping these in one place avoids magic strings scattered across data
/// sources and makes it obvious, at a glance, exactly which endpoints the
/// app depends on.
class ApiEndpoints {
  const ApiEndpoints._();

  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String posts = '/posts';
  static const String searchPosts = '/posts/search';

  static String postById(int id) => '/posts/$id';
}
