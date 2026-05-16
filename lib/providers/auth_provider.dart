import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/dev_users.dart';
import '../models/user.dart';
import '../models/enums.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final UserRepository _userRepository;
  final _secureStorage = const FlutterSecureStorage();

  // Key used to persist the active dev role across hot restarts.
  static const _kDevRoleKey = 'dev_mock_role';
  static const _kOnboardingKey = 'has_seen_onboarding';

  RegisteredUser? _currentUser;
  bool _loading = true;
  bool _hasSeenOnboarding = false;
  String? _error;

  AuthProvider({
    required AuthService authService,
    required UserRepository userRepository,
  })  : _authService = authService,
        _userRepository = userRepository {
    _init();
  }

  Future<void> _init() async {
    final seen = await _secureStorage.read(key: _kOnboardingKey);
    _hasSeenOnboarding = seen == 'true';

    // First launch: clear any stale dev session so the app starts fresh.
    if (!_hasSeenOnboarding && kDevMode) {
      await _secureStorage.delete(key: _kDevRoleKey);
    }

    _authService.authStateChanges.listen((fbUser) async {
      if (fbUser == null) {
        // DEV_MODE: restore the last mock session so it survives hot restarts.
        if (kDevMode) {
          final role = await _secureStorage.read(key: _kDevRoleKey);
          if (role != null) {
            _currentUser = _devUserForRole(role);
            _loading = false;
            notifyListeners();
            return;
          }
        }
        _currentUser = null;
      } else {
        try {
          _currentUser = await _userRepository.getUserById(fbUser.uid);
        } catch (_) {
          _currentUser = null;
        }
      }
      _loading = false;
      notifyListeners();
    });
  }

  Future<void> markOnboardingSeen() async {
    if (_hasSeenOnboarding) return;
    _hasSeenOnboarding = true;
    await _secureStorage.write(key: _kOnboardingKey, value: 'true');
    notifyListeners();
  }

  RegisteredUser? get currentUser => _currentUser;
  bool get loading => _loading;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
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
    } on FirebaseException catch (e) {
      _error = _friendlyAuthError(e.code);
    } catch (e) {
      _error = 'Something went wrong. Please try again.';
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
    } on FirebaseException catch (e) {
      _error = _friendlyAuthError(e.code);
    } catch (e) {
      _error = 'Something went wrong. Please try again.';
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

  static String _friendlyAuthError(String code) => switch (code) {
        // Auth errors
        'email-already-in-use' => 'An account with this email already exists.',
        'invalid-email' => 'Please enter a valid email address.',
        'weak-password' => 'Password must be at least 6 characters.',
        'user-not-found' => 'No account found with this email.',
        'wrong-password' || 'invalid-credential' => 'Incorrect email or password.',
        'user-disabled' => 'This account has been disabled.',
        'too-many-requests' => 'Too many attempts. Please try again later.',
        'network-request-failed' => 'No internet connection. Please try again.',
        // Firestore errors
        'permission-denied' => 'Account created but profile could not be saved. Please contact support.',
        'unavailable' => 'Service temporarily unavailable. Please try again.',
        _ => 'Something went wrong. Please try again.',
      };

  RegisteredUser _devUserForRole(String roleName) => switch (roleName) {
        'businessOwner' => DevUsers.businessOwner,
        'eventOrganizer' => DevUsers.eventOrganizer,
        'platformAdmin' => DevUsers.admin,
        _ => DevUsers.regularUser,
      };
}
