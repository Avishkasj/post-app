import 'package:equatable/equatable.dart';

/// The authenticated user, plus the session's access token.
///
/// Kept as a single entity (rather than splitting "user profile" and
/// "session token") because in this app's domain the two always travel
/// together - every place that needs the user also needs the token to
/// authenticate subsequent requests.
class AuthSession extends Equatable {
  const AuthSession({required this.user, required this.accessToken});

  final User user;
  final String accessToken;

  @override
  List<Object?> get props => [user, accessToken];
}

class User extends Equatable {
  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.image,
  });

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? image;

  String get fullName => '$firstName $lastName'.trim();

  /// Two-letter initials used as an avatar fallback, matching the design
  /// reference's circular initials avatar (e.g. "EH").
  String get initials {
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    final combined = '$f$l'.toUpperCase();
    return combined.isNotEmpty ? combined : username.substring(0, 1).toUpperCase();
  }

  @override
  List<Object?> get props => [id, username, email, firstName, lastName, image];
}
