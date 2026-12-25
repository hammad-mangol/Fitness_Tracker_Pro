import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../shell/app_shell.dart';
import '../../../onboarding/onboarding_screen.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.background,
          gradient: RadialGradient(
            center: Alignment(0, -0.65),
            radius: 1.1,
            colors: [
              Color(0xFF351508),
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PERFORMANCE TELEMETRY',
                  style: GoogleFonts.commissioner(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                Column(
                  children: [
                    Container(
                      height: 96,
                      width: 96,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.orange.withValues(alpha: 0.18),
                            blurRadius: 45,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.bolt_rounded,
                        color: AppColors.orange,
                        size: 58,
                      ),
                    ),
                    const SizedBox(height: 28),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.archivo(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                        children: [
                          TextSpan(text: 'FITNESS TRACKER '),
                          TextSpan(
                            text: 'PRO',
                            style: TextStyle(color: AppColors.orange),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Precision strength, conditioning,\nand recovery telemetry.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.commissioner(
                        color: AppColors.muted,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    SizedBox(
                      width: 176,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          minHeight: 4,
                          value: 0.72,
                          backgroundColor: AppColors.card,
                          valueColor: AlwaysStoppedAnimation(
                            AppColors.orange,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => AppConfig.supabaseEnabled && Supabase.instance.client.auth.currentSession != null ? const AppShell() : const OnboardingScreen())),
                      icon: Text(
                        'TAP TO ENTER',
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 1,
                          color: AppColors.muted,
                        ),
                      ),
                      label: Icon(
                        Icons.arrow_forward,
                        color: AppColors.orange,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
