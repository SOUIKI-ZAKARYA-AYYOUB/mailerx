import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>[
      'email',
      'https://www.googleapis.com/auth/gmail.readonly',
      'https://www.googleapis.com/auth/gmail.modify',
    ],
    clientId:
        '616740879131-t3puhogsn2nvlvsutpvelaqqdqdn1bop.apps.googleusercontent.com',
  );

  GoogleSignInAccount? _currentUser;
  bool _isLoading = false;

  GoogleSignInAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _googleSignIn.onCurrentUserChanged.listen((GoogleSignInAccount? account) {
      _currentUser = account;
      notifyListeners();
    });

    _googleSignIn
        .signInSilently()
        .then((account) {
          _currentUser = account;
          notifyListeners();
        })
        .catchError((error) {
          print('Silent sign in failed: $error');
        });
  }

  Future<UserModel?> signInWithGoogle() async {
    try {
      print('🔄 Starting Google Sign In...');
      final GoogleSignInAccount? account = await _googleSignIn.signIn();

      if (account != null) {
        print('✅ Google account selected: ${account.email}');
        final GoogleSignInAuthentication auth = await account.authentication;

        print(
          '🔑 Authentication received, access token: ${auth.accessToken != null ? 'YES' : 'NO'}',
        );

        final user = UserModel(
          id: account.id,
          email: account.email,
          displayName: account.displayName ?? '',
          photoUrl: account.photoUrl ?? '',
          accessToken: auth.accessToken ?? '',
        );

        _currentUser = account;
        notifyListeners();

        print('👤 User model created successfully');
        return user;
      } else {
        print('❌ No account selected');
      }
    } catch (error) {
      print('💥 Error signing in with Google: $error');
    }
    return null;
  }

  Future<void> signOut() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _googleSignIn.signOut();
      _currentUser = null;
    } catch (error) {
      print('Error signing out: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
