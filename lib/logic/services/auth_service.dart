import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../config/oauth_config.dart';
import '../../data/models/user_model.dart';

class AuthService with ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: googleScopes,
    // Web uses the direct clientId, native platforms use serverClientId to satisfy Play Services.
    clientId: kIsWeb ? googleClientId : null,
    serverClientId: kIsWeb ? null : googleClientId,
    forceCodeForRefreshToken: !kIsWeb,
  );

  UserModel? _user;
  final StreamController<UserModel?> _userController =
      StreamController<UserModel?>.broadcast();
  late final Future<void> _initialization = _initialize();

  Stream<UserModel?> get user => _userController.stream;

  AuthService() {
    _initialization;
  }

  Future<void> ensureInitialized() => _initialization;

  Future<void> _initialize() async {
    try {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser != null) {
        _user = UserModel(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          displayName: firebaseUser.displayName ?? '',
          photoUrl: firebaseUser.photoURL ?? '',
          accessToken: '',
        );
        _userController.add(_user);
      }

      // Try silent Google sign-in to restore session on app relaunch.
      GoogleSignInAccount? account = _googleSignIn.currentUser;
      account ??= await _googleSignIn.signInSilently();

      if (account != null) {
        final auth = await account.authentication;
        _user = UserModel(
          id: account.id,
          email: account.email,
          displayName: account.displayName ?? '',
          photoUrl: account.photoUrl ?? '',
          accessToken: auth.accessToken ?? '',
        );
        _userController.add(_user);
      } else {
        _userController.add(null);
      }
    } catch (error) {
      print('Error initializing auth: $error');
      _userController.add(null);
    }
    notifyListeners();
  }

  Future<bool> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account != null) {
        final GoogleSignInAuthentication auth = await account.authentication;

        // Also sign into Firebase to keep auth state in sync
        final credential = GoogleAuthProvider.credential(
          accessToken: auth.accessToken,
          idToken: auth.idToken,
        );
        await _firebaseAuth.signInWithCredential(credential);

        _user = UserModel(
          id: account.id,
          email: account.email,
          displayName: account.displayName ?? '',
          photoUrl: account.photoUrl ?? '',
          accessToken: auth.accessToken ?? '',
        );

        _userController.add(_user);
        notifyListeners();
        return true;
      }
    } catch (error) {
      print('Error signing in with Google: $error');
      _userController.add(null);
    }
    return false;
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
    _user = null;
    _userController.add(null);
    notifyListeners();
  }

  UserModel? get currentUser => _user;

  String? get email => _user?.email;

  String? get displayName => _user?.displayName;

  bool get isAuthenticated => _user != null;

  /// Refresh and return a valid Google access token for Gmail API calls.
  /// Falls back to silent sign-in if needed.
  Future<String?> getAccessToken() async {
    try {
      await _initialization;

      GoogleSignInAccount? account = _googleSignIn.currentUser;
      // Always attempt silent sign-in to refresh an expired token.
      account = await _googleSignIn.signInSilently();
      account ??= _googleSignIn.currentUser;
      // If we still don't have an account, fall back to an interactive sign-in to get a fresh token.
      account ??= await _googleSignIn.signIn();
      if (account == null) return null;

      final auth = await account.authentication;
      final token = auth.accessToken;

      if (token != null) {
        _user = UserModel(
          id: account.id,
          email: account.email,
          displayName: account.displayName ?? '',
          photoUrl: account.photoUrl ?? '',
          accessToken: token,
        );
        _userController.add(_user);
        notifyListeners();
      }
      return token;
    } catch (e) {
      print('Error refreshing access token: $e');
      return null;
    }
  }

  Future<String?> getFirebaseIdToken({bool forceRefresh = false}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return await user.getIdToken(forceRefresh);
  }

  @override
  void dispose() {
    _userController.close();
    super.dispose();
  }
}
