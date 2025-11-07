import 'package:flutter/foundation.dart';
import 'package:myapp/models/user.dart';
import 'package:myapp/repositories/auth_repository.dart';

class AuthState extends ChangeNotifier {
  final IAuthRepository _repo;
  AuthState(this._repo);

  String? _token;
  AppUser? _user;
  bool _loading = false;
  String? _error;

  String? get token => _token;
  AppUser? get user => _user;
  bool get isAuthenticated => _token != null && _user != null;
  bool get isLoading => _loading;
  String? get error => _error;

  bool isEventSaved(String eventId) => _user?.savedEvents.contains(eventId) ?? false;

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _setLoading(true);
    try {
      await _repo.register(email: email, password: password, displayName: displayName);
      final tok = await _repo.login(email: email, password: password);
      _token = tok;
      _user = await _repo.me(tok);
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      final tok = await _repo.login(email: email, password: password);
      _token = tok;
      _user = await _repo.me(tok);
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshMe() async {
    if (_token == null) return;
    try {
      _user = await _repo.me(_token!);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> updateProfile({String? name, DateTime? birthday, String? username, String? location}) async {
    if (_token == null) return;
    _setLoading(true);
    try {
      // Backend only supports displayName for now; map name -> displayName.
      _user = await _repo.updateMe(_token!, displayName: name);
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    final tok = _token;
    _token = null;
    _user = null;
    notifyListeners();
    if (tok != null) {
      await _repo.logout(tok);
    }
  }

  Future<void> saveEvent(String eventId) async {
    if (_token == null) return;
    _setLoading(true);
    try {
      _user = await _repo.saveEvent(_token!, eventId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> unsaveEvent(String eventId) async {
    if (_token == null) return;
    _setLoading(true);
    try {
      _user = await _repo.unsaveEvent(_token!, eventId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}
