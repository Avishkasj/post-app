/// Shared, hand-written JSON fixtures modeled on real DummyJSON responses.
/// Centralized here so every test file that needs "a valid login response"
/// or "a valid post" uses the exact same shape.
library;

Map<String, dynamic> loginResponseJson({
  int id = 1,
  String username = 'emilys',
  String accessToken = 'test-access-token',
}) {
  return {
    'id': id,
    'username': username,
    'email': '$username@example.com',
    'firstName': 'Emily',
    'lastName': 'Johnson',
    'gender': 'female',
    'image': 'https://dummyjson.com/icon/$username/128',
    'accessToken': accessToken,
    'refreshToken': 'test-refresh-token',
  };
}

Map<String, dynamic> currentUserJson({int id = 1, String username = 'emilys'}) {
  return {
    'id': id,
    'username': username,
    'email': '$username@example.com',
    'firstName': 'Emily',
    'lastName': 'Johnson',
    'gender': 'female',
    'image': 'https://dummyjson.com/icon/$username/128',
  };
}

Map<String, dynamic> postJson({
  int id = 1,
  String title = 'Sample post title',
  int userId = 9,
  int likes = 12,
  int dislikes = 1,
}) {
  return {
    'id': id,
    'title': title,
    'body': 'Sample post body content used for testing purposes.',
    'tags': ['tech', 'flutter'],
    'reactions': {'likes': likes, 'dislikes': dislikes},
    'views': 2300,
    'userId': userId,
  };
}

Map<String, dynamic> paginatedPostsJson({
  int total = 100,
  int skip = 0,
  int limit = 10,
  int? count,
}) {
  final n = count ?? limit;
  return {
    'posts': List.generate(n, (i) => postJson(id: skip + i + 1, title: 'Post ${skip + i + 1}')),
    'total': total,
    'skip': skip,
    'limit': limit,
  };
}
