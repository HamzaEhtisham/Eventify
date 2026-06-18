import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAdmin = false;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (user == null) {
        _isAdmin = false;
        notifyListeners();
      } else {
        // Fetch role from Firestore
        try {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();
          if (doc.exists && doc.data()?['role'] == 'admin') {
            _isAdmin = true;
          } else {
            _isAdmin = false;
          }
        } catch (e) {
          debugPrint('Error loading user role: $e');
          _isAdmin = false;
        }
        notifyListeners();
      }
    });
  }

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  String get userEmail => _user?.email ?? '';
  String get userId => _user?.uid ?? '';
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAdmin => _isAdmin;

  void setAdmin(bool val) {
    _isAdmin = val;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Verify Admin Password from Firestore
  Future<bool> verifyAdminPassword(String enteredPassword) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('admin_config')
          .doc('settings')
          .get();

      if (!doc.exists) {
        // Seed default admin password if config does not exist yet
        await FirebaseFirestore.instance
            .collection('admin_config')
            .doc('settings')
            .set({'admin_password': 'admin123'});
        return enteredPassword == 'admin123';
      }

      final dbPassword = doc.data()?['admin_password'];
      final matches = dbPassword == enteredPassword;
      if (matches) {
        _isAdmin = true;
        notifyListeners();
      }
      return matches;
    } catch (e) {
      debugPrint('Error verifying admin password: $e');
      return false;
    }
  }

  // Register with email and password and save to Firestore
  Future<bool> signUp(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (credential.user != null) {
        // Save user details to Firestore 'users' collection
        await FirebaseFirestore.instance
            .collection('users')
            .doc(credential.user!.uid)
            .set({
          'email': email.trim(),
          'createdAt': FieldValue.serverTimestamp(),
          'role': 'user',
        });
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Login with email and password
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    _isAdmin = false;
    notifyListeners();
  }

  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'The password is too weak.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}
