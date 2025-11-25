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

  AuthService() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      if (await _googleSignIn.isSignedIn()) {
        final account = _googleSignIn.currentUser;
        if (account != null) {
          final auth = await account.authentication;
          _user = UserModel(
            id: account.id,
            email: account.email,
            displayName: account.displayName ?? '',
            photoUrl: account.photoUrl ?? '',
            accessToken: auth.accessToken ?? '',
            idToken: auth.idToken ?? '',
          );
          if (_user!.idToken.isNotEmpty) {
            _backendToken = await BackendService.instance.authenticateWithBackend(_user!);
          }
          _userController.add(_user);
        }
      } else {
        _userController.add(null);
      }
    } catch (error) {
      print('Error initializing auth: $error');
      _userController.add(null);
    }
    notifyListeners();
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
        
        // authenticate with backend to get app token for usage tracking
        if (_user!.idToken.isNotEmpty) {
          _backendToken = await BackendService.instance.authenticateWithBackend(_user!);
        }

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
