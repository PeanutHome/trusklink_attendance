import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/service_providers.dart';

enum AuthMode { login, register }

class LoginState {
  final bool isLoading;
  final String? errorMessage;
  final AuthMode mode;

  const LoginState({
    this.isLoading = false,
    this.errorMessage,
    this.mode = AuthMode.login,
  });

  LoginState copyWith({
    bool? isLoading,
    String? errorMessage,
    AuthMode? mode,
    bool clearError = false,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      mode: mode ?? this.mode,
    );
  }
}

class LoginNotifier extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  void toggleMode() {
    state = state.copyWith(
      mode: state.mode == AuthMode.login ? AuthMode.register : AuthMode.login,
      clearError: true,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<bool> submit({
    required String email,
    required String password,
    String? fullName,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final authService = ref.read(authServiceProvider);

      if (state.mode == AuthMode.register) {
        if (fullName == null || fullName.trim().isEmpty) {
          state = state.copyWith(
            isLoading: false,
            errorMessage: 'Full name is required.',
          );
          return false;
        }

        await authService.signUp(
          email: email.trim(),
          password: password,
          fullName: fullName.trim(),
        );
      } else {
        await authService.signIn(email: email.trim(), password: password);
      }

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _parseError(e));
      return false;
    }
  }

  String _parseError(Object error) {
    final message = error.toString();
    if (message.contains('Invalid login credentials')) {
      return 'Invalid email or password.';
    }
    if (message.contains('User already registered')) {
      return 'An account with this email already exists.';
    }
    if (message.contains('Password should be at least')) {
      return 'Password must be at least 6 characters.';
    }
    return 'Something went wrong. Please try again.';
  }
}

final loginProvider = NotifierProvider.autoDispose<LoginNotifier, LoginState>(
  LoginNotifier.new,
);
