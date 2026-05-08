import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/dev_users.dart';
import '../models/user.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final UserRepository _userRepository;
  final _secureStorage = const FlutterSecureStorage();

  // Key used to persist the active dev role across hot restarts.
  static const _kDevRoleKey = 'dev_mock_role';

  RegisteredUser? _currentUser;
  bool _loading = false;
  String? _error;

  AuthProvider({
    required AuthService authService,
    required UserRepository userRepository,
  })  : _authService = authService,
        _userRepository = userRepository {
    _authService.authStateChanges.listen((fbUser) async {
      if (fbUser == null) {
        // DEV_MODE: restore the last mock session so it survives hot restarts.
        if (kDevMode) {
          final role = await _secureStorage.read(key: _kDevRoleKey);
          if (role != null) {
            _currentUser = _devUserForRole(role);
            notifyListeners();
            return;
          }
        }
        _currentUser = null;
      } else {
        _currentUser = await _userRepository.getUserById(fbUser.uid);
      }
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
  }) async {
    _setLoading(true);
    try {
      _currentUser = await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
        username: username,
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
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void mockSignIn(String email) {
    _currentUser = RegisteredUser(
      userId: 'mock-${DateTime.now().millisecondsSinceEpoch}',
      fullName: 'Demo User',
      email: email,
      phone: '',
      username: email.split('@').first,
    );
    _error = null;
    notifyListeners();
  }

  void mockSignUp({
    required String fullName,
    required String email,
    required String phone,
    required String username,
  }) {
    _currentUser = RegisteredUser(
      userId: 'mock-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName,
      email: email,
      phone: phone,
      username: username,
    );
    _error = null;
    notifyListeners();
  }

  // DEV_MODE: instantly authenticates as [user] and persists the role in
  // secure storage so it survives hot restarts. Remove before production.
  void devSignIn(RegisteredUser user) {
    _currentUser = user;
    _error = null;
    notifyListeners();
    _secureStorage.write(key: _kDevRoleKey, value: user.role.name);
  }

  /// Dev-only: bypass Firebase and set a mock user directly.
  void setDevUser(RegisteredUser user) {
    _currentUser = user;
    _error = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
    if (kDevMode) await _secureStorage.delete(key: _kDevRoleKey);
    _currentUser = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  RegisteredUser _devUserForRole(String roleName) => switch (roleName) {
        'businessOwner' => DevUsers.businessOwner,
        'eventOrganizer' => DevUsers.eventOrganizer,
        'platformAdmin' => DevUsers.admin,
        _ => DevUsers.regularUser,
      };
}
