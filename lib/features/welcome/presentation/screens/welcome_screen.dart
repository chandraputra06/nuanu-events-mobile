import 'package:material_ui/material_ui.dart';
import 'package:onboard_mobile/core/theme/app_theme.dart';
import 'package:onboard_mobile/core/widgets/primary_button.dart';
import 'package:onboard_mobile/features/auth/presentation/screens/auth_gate.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _handleGetStarted(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AuthGate()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Nuanu Events Management',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Welcome to Nuanu Events Management',
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Manage your event',
                style: textTheme.bodyLarge,
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Get Started',
                onPressed: () => _handleGetStarted(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
