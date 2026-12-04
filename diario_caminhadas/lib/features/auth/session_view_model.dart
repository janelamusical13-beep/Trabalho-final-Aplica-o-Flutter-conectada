import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'auth_service.dart';

class SessionViewModel extends ChangeNotifier {
  SessionViewModel(this._authService) {
    _sub = _authService.authStateChanges.listen((u) {
      user = u;
      notifyListeners();
    });
  }

  final AuthService _authService;
  late final StreamSubscription<User?> _sub;

  User? user;
  bool isLoading = false;
  String? errorMessage;

  Future<bool> submit(
    String email,
    String password, {
    required bool isRegister,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      if (isRegister) {
        await _authService.register(email, password);
      } else {
        await _authService.signIn(email, password);
      }
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message ?? 'Falha na autenticação (${e.code}).';
      return false;
    } catch (_) {
      errorMessage = 'Erro inesperado ao autenticar.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() => _authService.signOut();

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
