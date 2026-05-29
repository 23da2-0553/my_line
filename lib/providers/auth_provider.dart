import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';

class AppAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  User? _user;
  UserModel? _userProfile;
  bool _isLoading = false;
  String _errorMessage = '';

  AppAuthProvider() {
    // Synchronously capture cached Firebase session to prevent race condition on startup
    _user = _authService.currentUser;
    if (_user != null) {
      _fetchUserProfile(_user!.uid);
    }

    _authService.authStateChanges.listen((user) async {
      _user = user;
      if (user != null) {
        await _fetchUserProfile(user.uid);
      } else {
        _userProfile = null;
      }
      notifyListeners();
    });
  }

  User? get user => _user;
  UserModel? get userProfile => _userProfile;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> _fetchUserProfile(String uid) async {
    _userProfile = await _firestoreService.getUserProfile(uid);
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    try {
      await _authService.signInWithEmailAndPassword(email, password);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    _setLoading(true);
    try {
      final credential = await _authService.registerWithEmailAndPassword(email, password);
      if (credential?.user != null) {
        final newUser = UserModel(
          uid: credential!.user!.uid,
          email: email,
          displayName: name,
        );
        await _firestoreService.createUserProfile(newUser);
      }
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateProfile(UserModel updatedProfile) async {
    _setLoading(true);
    try {
      await _firestoreService.updateUserProfile(updatedProfile);
      _userProfile = updatedProfile;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) {
      _errorMessage = '';
    }
    notifyListeners();
  }

  void _setError(String msg) {
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring('Exception: '.length);
    }
    _errorMessage = msg;
    notifyListeners();
  }
}
