import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../config/oauth_config.dart';
import '../models/user_model.dart';

class AuthService with ChangeNotifier {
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

  Stream<UserModel?> get user => _userController.stream;

  AuthService() {
    // Initialize and check for existing sign-in
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // Check if user is already signed in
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
          );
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

  Future<bool> signInWithGoogle() async {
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
    await _googleSignIn.signOut();
    _user = null;
    _userController.add(null);
    notifyListeners();
  }

  UserModel? get currentUser => _user;

  String? get email => _user?.email;

  String? get displayName => _user?.displayName;

  bool get isAuthenticated => _user != null;

  @override
  void dispose() {
    _userController.close();
    super.dispose();
  }
}
