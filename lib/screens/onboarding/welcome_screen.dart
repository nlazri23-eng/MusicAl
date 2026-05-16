import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/gradient_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 2),
              _buildLogo(),
              const SizedBox(height: 32),
              _buildHeadline(),
              const Spacer(flex: 3),
              _buildActions(context),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        // Logo placeholder — replace with AssetImage when ready
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.music_note, color: Colors.white, size: 52),
        ),
        const SizedBox(height: 24),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
          ).createShader(bounds),
          child: const Text(
            'MusicAL',
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -1,
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'The crowd controls the music.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            color: Color(0xFF9E9E9E),
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Let your guests vote on what plays next —\nno DJ required.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFFBBBBBB),
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildHeadline() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: i == 0 ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            gradient: i == 0
                ? const LinearGradient(
                    colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
                  )
                : null,
            color: i == 0 ? null : const Color(0xFFE0E0E0),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        GradientButton(
          label: 'Get Started',
          onPressed: () async {
            await context.read<AuthProvider>().markOnboardingSeen();
            if (context.mounted) {
              Navigator.pushNamed(context, AppRoutes.planSelection);
            }
          },
          icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () async {
            await context.read<AuthProvider>().markOnboardingSeen();
            if (context.mounted) Navigator.pushNamed(context, AppRoutes.login);
          },
          child: RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              text: 'Already have an account?  ',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF9E9E9E),
              ),
              children: [
                TextSpan(
                  text: 'Log In',
                  style: TextStyle(
                    color: Color(0xFFE26E80),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
