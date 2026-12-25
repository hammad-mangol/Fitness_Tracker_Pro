import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../core/config/app_config.dart';
import '../../core/data/app_store.dart';
import '../shell/app_shell.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_back_button.dart';
import 'signup_screen.dart';
import 'forgot_password_flow.dart';
import '../splash/presentation/pages/splash_page.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool create = false;
  bool busy = false;
  bool obscurePassword = true;
  bool rememberMe = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!email.text.trim().contains('@') || password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid email and a password with at least 6 characters.')),
      );
      return;
    }
    if (!AppConfig.supabaseEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Supabase is not configured yet.')),
      );
      return;
    }
    setState(() => busy = true);
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email.text.trim(), password: password.text,
      );
      await AppStore.downloadProfile();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AppShell()),
          (route) => false,
        );
      }
    } on AuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not sign in: $e')),
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  InputDecoration _fieldDecoration({required String hint, required IconData icon, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.muted, fontSize: 14),
      prefixIcon: Icon(icon, color: AppColors.muted, size: 19),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.card.withValues(alpha: .80),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.white.withValues(alpha: .10)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.orange, width: 1.2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(builder: (context, constraints) {
        return Stack(children: [
          Positioned(
            top: -112, right: -92,
            child: Container(
              width: 310, height: 310,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppColors.orange.withValues(alpha: .17),
                  AppColors.red.withValues(alpha: .07),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                    child: Column(children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        GlassBackButton(onPressed: () => Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SplashPage()), (route) => false)),
                        Text('ATHLETE ACCESS', style: TextStyle(
                          color: AppColors.muted, fontSize: 11,
                          fontWeight: FontWeight.w600, letterSpacing: 1.1,
                        )),
                      ]),
                      const Spacer(),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(create ? 'Create Account' : 'Welcome Back',
                          style: TextStyle(color: AppColors.white, fontSize: 28,
                            height: 1.12, fontWeight: FontWeight.w800, letterSpacing: -.7)),
                      ),
                      const SizedBox(height: 10),
                      Align(alignment: Alignment.centerLeft, child: Text(
                        create ? 'Create your account to start tracking your fitness journey.'
                          : 'Sign in to sync your training blocks, streaks, and recovery metrics.',
                        style: TextStyle(color: AppColors.muted, fontSize: 14, height: 1.5),
                      )),
                      const SizedBox(height: 24),
                      _FieldLabel(create ? 'EMAIL ADDRESS' : 'EMAIL ADDRESS'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: TextStyle(color: AppColors.white, fontSize: 14),
                        decoration: _fieldDecoration(hint: 'you@fittrackpro.io', icon: Icons.mail_outline_rounded),
                      ),
                      const SizedBox(height: 18),
                      const _FieldLabel('PASSWORD'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: password,
                        obscureText: obscurePassword,
                        style: TextStyle(color: AppColors.white, fontSize: 14),
                        decoration: _fieldDecoration(
                          hint: 'Enter password', icon: Icons.lock_outline_rounded,
                          suffix: IconButton(
                            tooltip: obscurePassword ? 'Show password' : 'Hide password',
                            onPressed: () => setState(() => obscurePassword = !obscurePassword),
                            icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              color: AppColors.muted, size: 19),
                          ),
                        ),
                      ),
                      if (!create) ...[
                        const SizedBox(height: 12),
                        Row(children: [
                          SizedBox(width: 20, height: 20, child: Checkbox(
                            value: rememberMe, onChanged: (v) => setState(() => rememberMe = v ?? false),
                            activeColor: AppColors.orange,
                            checkColor: Colors.black,
                            side: BorderSide(color: AppColors.white.withValues(alpha: .25)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          )),
                          const SizedBox(width: 10),
                          Expanded(child: Text('Remember me', style: TextStyle(color: AppColors.muted, fontSize: 13))),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ForgotPasswordFlow())),
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                            child: Text('Forgot password?', style: TextStyle(color: AppColors.orange, fontSize: 12, fontWeight: FontWeight.w600)),
                          ),
                        ]),
                      ],
                      const SizedBox(height: 22),
                      SizedBox(width: double.infinity, height: 54, child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [AppColors.orange, AppColors.secondaryOrange]),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: ElevatedButton(
                          onPressed: busy ? null : submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent, disabledBackgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent, foregroundColor: Colors.black,
                            shape: const StadiumBorder(),
                          ),
                          child: busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                            : Text(create ? 'CREATE ACCOUNT' : 'SIGN IN', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: .7)),
                        ),
                      )),
                      const SizedBox(height: 24),
                      Row(children: [
                        Expanded(child: Divider(color: AppColors.white.withValues(alpha: .12))),
                        Padding(padding: EdgeInsets.symmetric(horizontal: 13), child: Text('OR CONTINUE WITH', style: TextStyle(color: AppColors.muted, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: .7))),
                        Expanded(child: Divider(color: AppColors.white.withValues(alpha: .12))),
                      ]),
                      const SizedBox(height: 18),
                      Row(children: [
                        Expanded(child: _SocialButton(icon: FontAwesomeIcons.google, label: 'Google')),
                        const SizedBox(width: 12),
                        Expanded(child: _SocialButton(icon: FontAwesomeIcons.apple, label: 'Apple')),
                      ]),
                      const Spacer(),
                      Center(child: Wrap(alignment: WrapAlignment.center, children: [
                        Text(create ? 'Already have an account? ' : 'New to Fitness Tracker Pro? ', style: TextStyle(color: AppColors.muted, fontSize: 13)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const SignUpScreen()),
                          ),
                          child: Text(create ? 'Sign In' : 'Create Account', style: TextStyle(color: AppColors.orange, fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                      ])),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Text(text, style: TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .7)),
  );
}

class _RoundBackButton extends StatelessWidget {
  const _RoundBackButton({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
    width: 42, height: 42,
    decoration: BoxDecoration(color: AppColors.card.withValues(alpha: .75), shape: BoxShape.circle,
      border: Border.all(color: AppColors.white.withValues(alpha: .10))),
    child: IconButton(onPressed: onTap, icon: Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.white),
      padding: EdgeInsets.zero, tooltip: 'Back'),
  );
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.icon, required this.label});
  final FaIconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: OutlinedButton(
      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label sign-in is not configured yet.')),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.white,
        backgroundColor: AppColors.card.withValues(alpha: .75),
        side: BorderSide(color: AppColors.white.withValues(alpha: .10)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        FaIcon(icon, size: 17, color: AppColors.white),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(color: AppColors.white, fontSize: 13, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}
