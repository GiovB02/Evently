import 'package:myapp/models/user.dart';

/// Contract for the real Auth API according to provided endpoints.
abstract class IAuthRepository {
  /// POST /auth/register -> returns User
  Future<AppUser> register({
    required String email,
    required String password,
    required String displayName,
  });

  /// POST /auth/login -> returns { token }
  Future<String> login({
    required String email,
    required String password,
  });

  /// GET /users/me -> returns User (requires Bearer token)
  Future<AppUser> me(String token);

  /// PUT /users/me -> returns User (requires Bearer token)
  Future<AppUser> updateMe(
    String token, {
    String? displayName,
  });

  /// POST /users/me/saved-events -> returns User (requires Bearer token)
  Future<AppUser> saveEvent(String token, String eventId);

  /// DELETE /users/me/saved-events/:eventId -> returns User (requires Bearer token)
  Future<AppUser> unsaveEvent(String token, String eventId);

  /// Optional helper for mock/clients to clear sessions
  Future<void> logout(String token);
}
