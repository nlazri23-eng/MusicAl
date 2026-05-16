import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/enums.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final UserRepository _userRepository;

  RegisteredUser? _currentUser;
  bool _loading = true;
  String? _error;

  AuthProvider({
    required AuthService authService,
    required UserRepository userRepository,
  })  : _authService = authService,
        _userRepository = userRepository {
    _authService.authStateChanges.listen((fbUser) async {
      if (fbUser == null) {
        _currentUser = null;
      } else {
        _currentUser = await _userRepository.getUserById(fbUser.uid);
      }
      _loading = false;
      notifyListeners();
    });
  }

  RegisteredUser? get currentUser => _currentUser;
  bool get loading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String username,
    UserRole role = UserRole.registeredUser,
  }) async {
    _setLoading(true);
    try {
      _currentUser = await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
        username: username,
        role: role,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      _currentUser = await _authService.signIn(
        email: email,
        password: password,
      );
      if (_currentUser == null) {
        await _authService.signOut();
        _error = 'No app profile found for this account.';
        return;
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Dev-only: bypass Firebase and set a mock user directly.
  void setDevUser(RegisteredUser user) {
    _currentUser = user;
    _error = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
