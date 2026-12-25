import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(builder: (context, constraints) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
          Image.asset('assets/images/onboarding_athlete.png', fit: BoxFit.contain, alignment: Alignment.topCenter),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xB0000000), Color(0x22000000), Color(0xFF090909)],
                stops: [0, .38, .78],
              ),
            ),
          ),
          Positioned(
            top: 0, left: 0, right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                      decoration: BoxDecoration(
                        color: AppColors.card.withValues(alpha: .78),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white.withValues(alpha: .12)),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.circle, color: AppColors.orange, size: 9),
                        SizedBox(width: 8),
                        Text('FITNESS TRACKER PRO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
                      ]),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AuthScreen())),
                      child: const Text('SIGN IN', style: TextStyle(color: Colors.white, fontSize: 12, letterSpacing: 1, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 22, right: 22, bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(children: [
                      Container(width: 32, height: 5, decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(8))),
                      const SizedBox(width: 6),
                      ...List.generate(2, (_) => Container(margin: const EdgeInsets.only(right: 6), width: 8, height: 5, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .32), borderRadius: BorderRadius.circular(8)))),
                    ]),
                    const SizedBox(height: 22),
                    const Text('Train With\nCinematic Precision.', style: TextStyle(fontSize: 34, height: 1.08, fontWeight: FontWeight.w800, letterSpacing: -.8, color: Colors.white)),
                    const SizedBox(height: 14),
                    Text('Track every rep, master progressive overload, and turn daily effort into measurable athletic power.', style: TextStyle(fontSize: 14, height: 1.6, color: Colors.white.withValues(alpha: .72))),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                      decoration: BoxDecoration(color: AppColors.card.withValues(alpha: .88), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withValues(alpha: .10))),
                      child: const Row(children: [
                        Expanded(child: _Metric(value: '240+', label: 'EXERCISES')),
                        Expanded(child: _Metric(value: 'Live', label: 'REST TIMERS')),
                        Expanded(child: _Metric(value: '360°', label: 'ANALYTICS')),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity, height: 56,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AuthScreen())),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange, foregroundColor: Colors.black, shape: const StadiumBorder(), elevation: 0),
                        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('GET STARTED', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1)), SizedBox(width: 10), Icon(Icons.arrow_forward_rounded, size: 19)]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(value, style: TextStyle(color: AppColors.orange, fontSize: 18, fontWeight: FontWeight.w800)),
    const SizedBox(height: 5),
    Text(label, style: TextStyle(color: AppColors.muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: .6)),
  ]);
}
