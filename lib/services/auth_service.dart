import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mailerx/models/user_model.dart';
import 'package:mailerx/services/backend_service.dart';

class AuthService with ChangeNotifier {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: const [
      'email',
      'https://www.googleapis.com/auth/gmail.readonly',
      'https://www.googleapis.com/auth/gmail.modify',
      'https://www.googleapis.com/auth/gmail.send',
    ],
    clientId: '616740879131-t3puhogsn2nvlvsutpvelaqqdqdn1bop.apps.googleusercontent.com',
  );

  UserModel? _user;
  String? _backendToken;
  final StreamController<UserModel?> _userController = StreamController<UserModel?>.broadcast();

  Stream<UserModel?> get user => _userController.stream;
  UserModel? get currentUser => _user;
  bool get isAuthenticated => _user != null;
  String? get backendToken => _backendToken;

  Future<String> ensureBackendToken() async {
    if (_backendToken != null && _backendToken!.isNotEmpty) {
      return _backendToken!;
    }

    await _refreshUserFromGoogle();
    final user = _user;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    // No more ID token check here
    _backendToken = await BackendService.instance.authenticateWithBackend(user);
    notifyListeners();
    return _backendToken!;
  }

  AuthService() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await _refreshUserFromGoogle();

      // Authenticate with backend if we have a user (no ID token requirement)
      if (_user != null) {
        _backendToken = await _authenticateWithBackendOptional(_user!);
      }

      _userController.add(_user);
    } catch (error) {
      print('Error initializing auth: $error');
      _userController.add(null);
    }
    notifyListeners();
  }

  Future<void> _refreshUserFromGoogle() async {
    try {
      GoogleSignInAccount? account = _googleSignIn.currentUser;
      account ??= await _googleSignIn.signInSilently();

      if (account == null) {
        _user = null;
        _backendToken = null;
        return;
      }

      final auth = await account.authentication;
      _user = UserModel(
        id: account.id,
        email: account.email,
        displayName: account.displayName ?? '',
        photoUrl: account.photoUrl ?? '',
        accessToken: auth.accessToken ?? '',
        // you can still keep this if your model expects it; it's just not required anymore
        idToken: auth.idToken ?? '',
      );
    } catch (e) {
      print('Error refreshing Google session: $e');
      _user = null;
      _backendToken = null;
    }
  }

  Future<String?> _authenticateWithBackendOptional(UserModel user) async {
    try {
      return await BackendService.instance.authenticateWithBackend(user);
    } catch (e) {
      print('Backend auth failed (continuing without backend): $e');
      return null;
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account != null) {
        final GoogleSignInAuthentication auth = await account.authentication;

        _user = UserModel(
          id: account.id,
          email: account.email,
          displayName: account.displayName ?? '',
          photoUrl: account.photoUrl ?? '',
          accessToken: auth.accessToken ?? '',
          idToken: auth.idToken ?? '',
        );

        // Always try backend when we have a user, but don't block sign-in if it's offline
        _backendToken = await _authenticateWithBackendOptional(_user!);

        _userController.add(_user);
        notifyListeners();
        return _user;
      }
    } catch (error) {
      print('Error signing in with Google: $error');
      _userController.add(null);
    }
    return null;
  }

  Future<void> signOut() async {
    await _googleSignOutSafe();
    _user = null;
    _backendToken = null;
    _userController.add(null);
    notifyListeners();
  }

  Future<void> _googleSignOutSafe() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      print('Error during Google sign out: $e');
    }
  }

  @override
  void dispose() {
    _userController.close();
    super.dispose();
  }
}
