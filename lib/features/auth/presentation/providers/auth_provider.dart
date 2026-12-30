import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onboard_mobile/core/providers.dart';
import 'package:onboard_mobile/features/auth/data/auth_repository.dart';
import 'package:onboard_mobile/features/auth/data/models/auth_user.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(dioClientProvider),
    ref.watch(tokenStorageProvider),
  ),
);

final authProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthState {
  const AuthState({this.user, this.message});

  final AuthUser? user;

  final String? message;
}

class AuthNotifier extends AsyncNotifier<AuthState> {
  String? _expiredMessage;

  @override
  Future<AuthState> build() async {
    _expiredMessage = null;
    final subscription = ref.watch(sessionExpiredProvider).stream.listen((_) {
      _expiredMessage = 'Sesi telah berakhir. Silakan login kembali.';
      state = AsyncData(AuthState(message: _expiredMessage));
    });
    ref.onDispose(subscription.cancel);

    final user = await ref.watch(authRepositoryProvider).restoreSession();
    return AuthState(
      user: user,
      message: user == null ? _expiredMessage : null,
    );
  }

  Future<void> login(String email, String password) async {
    final user = await ref.read(authRepositoryProvider).login(email, password);
    state = AsyncData(AuthState(user: user));
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(AuthState());
  }
}