import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignupState {
  final String email;
  final String password;
  final String confirmPassword;
  final String? error;
  final bool loading;

  SignupState({
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.error,
    this.loading = false,
  });

  SignupState copyWith({
    String? email,
    String? password,
    String? confirmPassword,
    String? error,
    bool? loading,
  }) {
    return SignupState(
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      error: error,
      loading: loading ?? this.loading,
    );
  }
}

class SignupNotifier extends StateNotifier<SignupState> {
  final FirebaseAuth _auth;
  SignupNotifier(this._auth) : super(SignupState());

  void setEmail(String value) => state = state.copyWith(email: value);
  void setPassword(String value) => state = state.copyWith(password: value);
  void setConfirmPassword(String value) =>
      state = state.copyWith(confirmPassword: value);

  Future<bool> register() async {
    // Validation
    if (state.email.isEmpty || state.password.isEmpty || state.confirmPassword.isEmpty) {
      state = state.copyWith(error: 'All fields are required');
      return false;
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(state.email)) {
      state = state.copyWith(error: 'Invalid email');
      return false;
    }
    if (state.password.length < 6) {
      state = state.copyWith(error: 'Password too short');
      return false;
    }
    if (state.password != state.confirmPassword) {
      state = state.copyWith(error: 'Passwords do not match');
      return false;
    }

    state = state.copyWith(error: null, loading: true);
    try {
      await _auth.createUserWithEmailAndPassword(
        email: state.email.trim(),
        password: state.password,
      );
      state = state.copyWith(loading: false);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(error: e.message, loading: false);
      return false;
    } catch (e) {
      state = state.copyWith(error: e.toString(), loading: false);
      return false;
    }
  }
}

final signupProvider =
StateNotifierProvider<SignupNotifier, SignupState>((ref) {
  return SignupNotifier(FirebaseAuth.instance);
});
