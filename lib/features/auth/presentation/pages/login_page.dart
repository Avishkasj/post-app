import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/primary_button.dart';

/// The login screen. Follows the layout of the design reference
/// (`uis/01_login`) closely: a green gradient header sized to roughly a
/// third of the screen with a brand mark, and a white "Welcome Back" card
/// below holding the form, Remember me / Forgot password, the primary
/// Login button, an "or" divider, a secondary "Login with Google" action,
/// and a sign-up link.
///
/// The mock's "Email Address" field is a "Username" field here instead -
/// DummyJSON authenticates by username, not email, so labeling it "Email
/// Address" would be misleading about what to actually type in.
/// "Forgot password" and "Login with Google" have no backing DummyJSON
/// feature, so - like the spec's own sanctioned "Sign up" - they show a
/// honest "coming soon" message rather than doing nothing or faking a flow.
///
/// All authentication logic lives in [AuthBloc] - this widget only reads
/// controller text, runs client-side form validation, and dispatches
/// [AuthLoginSubmitted].
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
          AuthLoginSubmitted(
            username: _usernameController.text.trim(),
            password: _passwordController.text,
            rememberMe: _rememberMe,
          ),
        );
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon.')));
  }

  @override
  Widget build(BuildContext context) {
    // Login-failure/network-error messages are surfaced by a BlocListener
    // at the app-root `_AuthGate` level (see app.dart), not here - this
    // page is torn down and rebuilt every time AuthBloc passes through
    // AuthLoading, so a listener local to this widget would never
    // observe the AuthLoading -> AuthUnauthenticated(failure) transition.
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      _Header(height: constraints.maxHeight * 0.34),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                          child: _LoginForm(
                            formKey: _formKey,
                            usernameController: _usernameController,
                            passwordController: _passwordController,
                            obscurePassword: _obscurePassword,
                            onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
                            rememberMe: _rememberMe,
                            onRememberMeChanged: (value) => setState(() => _rememberMe = value ?? true),
                            usernameValidator: _validateUsername,
                            passwordValidator: _validatePassword,
                            onSubmit: _submit,
                            onForgotPasswordTap: () => _showComingSoon('Password recovery'),
                            onGoogleTap: () => _showComingSoon('Google login'),
                            onSignUpTap: () => _showComingSoon('Registration'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height.clamp(160, 320),
      decoration: const BoxDecoration(gradient: AppColors.loginHeaderGradient),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.article_rounded, color: AppColors.white, size: 44),
          SizedBox(height: 12),
          Text(
            'PostBay',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.formKey,
    required this.usernameController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.rememberMe,
    required this.onRememberMeChanged,
    required this.usernameValidator,
    required this.passwordValidator,
    required this.onSubmit,
    required this.onForgotPasswordTap,
    required this.onGoogleTap,
    required this.onSignUpTap,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final bool rememberMe;
  final ValueChanged<bool?> onRememberMeChanged;
  final String? Function(String?) usernameValidator;
  final String? Function(String?) passwordValidator;
  final VoidCallback onSubmit;
  final VoidCallback onForgotPasswordTap;
  final VoidCallback onGoogleTap;
  final VoidCallback onSignUpTap;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Welcome Back',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.onSurface),
          ),
          const SizedBox(height: 22),
          AuthTextField(
            controller: usernameController,
            hintText: 'Username',
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            validator: usernameValidator,
            autofillHints: const [AutofillHints.username],
          ),
          const SizedBox(height: 14),
          AuthTextField(
            controller: passwordController,
            hintText: 'Password',
            obscureText: obscurePassword,
            textInputAction: TextInputAction.done,
            validator: passwordValidator,
            autofillHints: const [AutofillHints.password],
            suffixIcon: IconButton(
              icon: Icon(
                obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: AppColors.secondary,
              ),
              onPressed: onToggleObscure,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              SizedBox(
                height: 24,
                width: 24,
                child: Checkbox(
                  value: rememberMe,
                  onChanged: onRememberMeChanged,
                  activeColor: AppColors.primary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
              const SizedBox(width: 8),
              const Text('Remember me', style: TextStyle(color: AppColors.secondary, fontSize: 13.5)),
              const Spacer(),
              GestureDetector(
                onTap: onForgotPasswordTap,
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(color: AppColors.primary, fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              return PrimaryButton(
                label: 'Login',
                isLoading: state is AuthLoading,
                onPressed: onSubmit,
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('or', style: TextStyle(color: AppColors.secondary.withValues(alpha: 0.8))),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: onGoogleTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _GoogleBadge(),
                const SizedBox(width: 10),
                const Text('Login with Google', style: TextStyle(color: AppColors.onSurface, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Not a member? ", style: TextStyle(color: AppColors.secondary)),
              GestureDetector(
                onTap: onSignUpTap,
                child: const Text(
                  'Sign up',
                  style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A small "G" mark for the Google login button. Deliberately not the
/// literal trademarked four-color Google "G" (which would need a bundled
/// image asset) - just a lightweight, self-contained badge that reads as
/// "Google" alongside the button's own label text.
class _GoogleBadge extends StatelessWidget {
  const _GoogleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      width: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.line),
      ),
      child: const Text(
        'G',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF4285F4)),
      ),
    );
  }
}
