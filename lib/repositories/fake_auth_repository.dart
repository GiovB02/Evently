import 'dart:math';

import 'package:myapp/models/user.dart';
import 'package:myapp/repositories/auth_repository.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => 'AuthException: $message';
}

class _UserRecord {
  final AppUser user;
  final String passwordHash; // Plain for demo; DO NOT in real app
  _UserRecord({required this.user, required this.passwordHash});
}

class FakeAuthRepository implements IAuthRepository {
  final Map<String, _UserRecord> _usersByEmail = {}; // key: email
  final Map<String, String> _tokens = {}; // token -> email

  // Simulate network latency
  Future<void> _latency() async => Future<void>.delayed(const Duration(milliseconds: 400));

  String _generateId() => DateTime.now().microsecondsSinceEpoch.toString();
  String _generateToken(String email) {
    // Avoid bit-shifts that can behave differently on Web (1<<32 -> 0). Use a safe constant.
    final rand = Random().nextInt(0x7fffffff); // 2^31 - 1
    return 'fake_${email.hashCode}_${rand.toRadixString(16)}';
  }

  FakeAuthRepository() {
    // Seed demo user for quick access
    final email = 'demo@evently.app';
    final user = AppUser(
      uid: _generateId(),
      email: email,
      name: 'Invitada Demo',
      birthday: DateTime(2000, 1, 1),
      createdAt: DateTime.now(),
      friends: const [],
      savedEvents: const [],
      attendingEvents: const [],
    );
    _usersByEmail[email] = _UserRecord(user: user, passwordHash: '1234');
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    await _latency();
    final normalized = email.trim().toLowerCase();
    if (_usersByEmail.containsKey(normalized)) {
      throw AuthException('El email ya está registrado');
    }
    final user = AppUser(
      uid: _generateId(),
      email: normalized,
      name: displayName.trim(),
      createdAt: DateTime.now(),
      friends: const [],
      savedEvents: const [],
      attendingEvents: const [],
    );
    _usersByEmail[normalized] = _UserRecord(user: user, passwordHash: password); // store plain for mock
    return user;
  }

  @override
  Future<String> login({
    required String email,
    required String password,
  }) async {
    await _latency();
    final normalized = email.trim().toLowerCase();
    final rec = _usersByEmail[normalized];
    if (rec == null || rec.passwordHash != password) {
      throw AuthException('Credenciales inválidas');
    }
    // Reuse existing token if any
    final existing = _tokens.entries.where((e) => e.value == normalized).map((e) => e.key).toList();
    final token = existing.isNotEmpty ? existing.first : _generateToken(normalized);
    _tokens[token] = normalized;
    return token;
  }

  @override
  Future<AppUser> me(String token) async {
    await _latency();
    final email = _tokens[token];
    if (email == null) throw AuthException('Token inválido');
    final rec = _usersByEmail[email];
    if (rec == null) throw AuthException('Usuario no encontrado');
    return rec.user;
  }

  @override
  Future<AppUser> updateMe(String token, {String? displayName}) async {
    await _latency();
    final email = _tokens[token];
    if (email == null) throw AuthException('Token inválido');
    final rec = _usersByEmail[email];
    if (rec == null) throw AuthException('Usuario no encontrado');
    final updated = rec.user.copyWith(name: displayName);
    _usersByEmail[email] = _UserRecord(user: updated, passwordHash: rec.passwordHash);
    return updated;
  }

  @override
  Future<void> logout(String token) async {
    await _latency();
    _tokens.remove(token);
  }

  @override
  Future<AppUser> saveEvent(String token, String eventId) async {
    await _latency();
    final email = _tokens[token];
    if (email == null) throw AuthException('Token inválido');
    final rec = _usersByEmail[email];
    if (rec == null) throw AuthException('Usuario no encontrado');
    final set = {...rec.user.savedEvents, eventId};
    final updated = rec.user.copyWith(savedEvents: set.toList());
    _usersByEmail[email] = _UserRecord(user: updated, passwordHash: rec.passwordHash);
    return updated;
  }

  @override
  Future<AppUser> unsaveEvent(String token, String eventId) async {
    await _latency();
    final email = _tokens[token];
    if (email == null) throw AuthException('Token inválido');
    final rec = _usersByEmail[email];
    if (rec == null) throw AuthException('Usuario no encontrado');
    final list = List<String>.from(rec.user.savedEvents)..remove(eventId);
    final updated = rec.user.copyWith(savedEvents: list);
    _usersByEmail[email] = _UserRecord(user: updated, passwordHash: rec.passwordHash);
    return updated;
  }
}
