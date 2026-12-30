import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onboard_mobile/core/network/api_exception.dart';
import 'package:onboard_mobile/core/widgets/primary_button.dart';
import 'package:onboard_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:onboard_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:onboard_mobile/features/events/presentation/screens/event_list_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const loading = Scaffold(body: Center(child: CircularProgressIndicator()));

    return switch (ref.watch(authProvider)) {
      AsyncValue(isLoading: true) => loading,
      AsyncValue(:final error?) => _OfflineView(
        message: error is ApiException ? error.message : 'Gagal muat sesi.',
        onRetry: () => ref.invalidate(authProvider),
      ),
      AsyncValue(:final value?) =>
        value.user == null ? const LoginScreen() : const EventListScreen(),
      _ => loading,
    };
  } 
}

class _OfflineView extends StatelessWidget {
  const _OfflineView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Coba Lagi', onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}