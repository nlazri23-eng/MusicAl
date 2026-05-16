import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../models/user.dart';
import '../models/enums.dart';
import '../repositories/user_repository.dart';

class AuthService {
  final UserRepository _userRepository;
  final fb.FirebaseAuth _auth;

  AuthService({
    required UserRepository userRepository,
    fb.FirebaseAuth? auth,
  })  : _userRepository = userRepository,
        _auth = auth ?? fb.FirebaseAuth.instance;

  fb.User? get currentFirebaseUser => _auth.currentUser;
  Stream<fb.User?> get authStateChanges => _auth.authStateChanges();

  Future<RegisteredUser> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String username,
    UserRole role = UserRole.registeredUser,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    final user = switch (role) {
      UserRole.businessOwner => BusinessOwner(
          userId: uid,
          fullName: fullName,
          email: email,
          phone: phone,
          username: username,
          businessId: uid,
        ),
      UserRole.eventOrganizer => EventOrganizer(
          userId: uid,
          fullName: fullName,
          email: email,
          phone: phone,
          username: username,
          organizationName: fullName,
        ),
      UserRole.platformAdmin || UserRole.guest || UserRole.registeredUser =>
        RegisteredUser(
          userId: uid,
          fullName: fullName,
          email: email,
          phone: phone,
          username: username,
        ),
    };
    try {
      await _userRepository.createUser(user);
    } catch (e) {
      // Roll back the Auth account so the email is not permanently locked out.
      await credential.user!.delete();
      rethrow;
    }
    return user;
  }

  Future<RegisteredUser?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _userRepository.getUserById(credential.user!.uid);
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  bool hasRole(RegisteredUser user, UserRole required) =>
      user.role.index >= required.index;
}
