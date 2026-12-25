
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_back_button.dart';
import '../profile/fitness_profile_setup_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidePassword = true;
  bool _hideConfirm = true;
  bool _acceptedTerms = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _createAccount() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text;
    if (name.isEmpty) return _message('Please enter your full name.');
    if (!email.contains('@') || !email.contains('.')) return _message('Please enter a valid email address.');
    if (password.length < 8) return _message('Password must contain at least 8 characters.');
    if (password != _confirm.text) return _message('Passwords do not match.');
    if (!_acceptedTerms) return _message('Please accept the Terms of Service and Privacy Policy.');
    if (!AppConfig.supabaseEnabled) {
      _message('Supabase is not configured yet.');
      return;
    }
    setState(() => _busy = true);
    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email, password: password, data: {'name': name},
      );
      if (!mounted) return;
      if (response.session == null) {
        _message('Check your email to confirm your account, then sign in.');
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_name', name);
      await prefs.setString('profile_email', email);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => const FitnessProfileSetupScreen(),
      ));
    } on AuthException catch (e) {
      if (mounted) _message(e.message);
    } catch (e) {
      if (mounted) _message('Could not create the account: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _decoration(String hint, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: AppColors.muted, fontSize: 14),
    filled: true,
    fillColor: AppColors.card.withValues(alpha: .80),
    contentPadding: const EdgeInsets.fromLTRB(16, 13, 14, 13),
    suffixIcon: suffix,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: BorderSide(color: AppColors.white.withValues(alpha: .10)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: BorderSide(color: AppColors.orange, width: 1.2),
    ),
  );

  Widget _field(String label, TextEditingController controller, String hint,
      {TextInputType keyboard = TextInputType.text, bool obscure = false, Widget? suffix}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .55)),
      const SizedBox(height: 8),
      TextField(
        controller: controller,
        keyboardType: keyboard,
        obscureText: obscure,
        style: TextStyle(color: AppColors.white, fontSize: 14),
        decoration: _decoration(hint, suffix: suffix),
      ),
    ]);
  }

  Widget _visibility(bool hidden, VoidCallback toggle) => IconButton(
    onPressed: toggle,
    icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      color: AppColors.muted, size: 19),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        Positioned(
          top: -90, left: -85,
          child: Container(width: 290, height: 290,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                AppColors.red.withValues(alpha: .16),
                AppColors.orange.withValues(alpha: .12),
                Colors.transparent,
              ]))),
        ),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                children: [
                  Row(children: [
                    const GlassBackButton(),
                    const Spacer(),
                    Text('ATHLETE ACCESS', style: TextStyle(
                      color: AppColors.muted, fontSize: 11,
                      fontWeight: FontWeight.w700, letterSpacing: 1.2,
                    )),
                  ]),
                  const SizedBox(height: 34),
                  Text('Create Account', style: TextStyle(
                    color: AppColors.white, fontSize: 29, height: 1.12,
                    fontWeight: FontWeight.w800, letterSpacing: -.7,
                  )),
                  const SizedBox(height: 9),
                  Text('Join Fitness Tracker Pro and take control of your performance.',
                    style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5)),
                  const SizedBox(height: 25),
                  _field('FULL NAME', _name, 'Your full name'),
                  const SizedBox(height: 17),
                  _field('EMAIL ADDRESS', _email, 'athlete@fittrackpro.io', keyboard: TextInputType.emailAddress),
                  const SizedBox(height: 17),
                  _field('PASSWORD', _password, 'Minimum 8 characters', obscure: _hidePassword,
                    suffix: _visibility(_hidePassword, () => setState(() => _hidePassword = !_hidePassword))),
                  const SizedBox(height: 17),
                  _field('CONFIRM PASSWORD', _confirm, 'Repeat password', obscure: _hideConfirm,
                    suffix: _visibility(_hideConfirm, () => setState(() => _hideConfirm = !_hideConfirm))),
                  const SizedBox(height: 19),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 20, height: 20, child: Checkbox(
                      value: _acceptedTerms,
                      onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                      activeColor: AppColors.orange,
                      checkColor: Colors.black,
                      side: BorderSide(color: AppColors.white.withValues(alpha: .25)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    )),
                    const SizedBox(width: 10),
                    Expanded(child: Text(
                      'I agree to the Terms of Service and Privacy Policy.',
                      style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.45),
                    )),
                  ]),
                  const SizedBox(height: 22),
                  SizedBox(height: 54, child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [AppColors.orange, AppColors.secondaryOrange]),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: ElevatedButton(
                      onPressed: _busy ? null : _createAccount,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.black,
                        shape: const StadiumBorder(),
                      ),
                      child: _busy
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                        : const Text('CREATE ACCOUNT', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: .8)),
                    ),
                  )),
                  const SizedBox(height: 25),
                  Center(child: Wrap(alignment: WrapAlignment.center, children: [
                    Text('Already have an account? ', style: TextStyle(color: AppColors.muted, fontSize: 13)),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text('Sign In', style: TextStyle(color: AppColors.orange, fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                  ])),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
