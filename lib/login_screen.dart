import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_responsive_login_ui/bloc/auth_bloc.dart';
import 'package:flutter_responsive_login_ui/pallete.dart';
import 'package:flutter_responsive_login_ui/widgets/gradient_button.dart';
import 'package:flutter_responsive_login_ui/widgets/login_field.dart';
import 'package:flutter_responsive_login_ui/widgets/social_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  bool _isSignUp = false;
  String? _localError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  void _toggleMode() {
    FocusScope.of(context).unfocus();
    setState(() {
      _isSignUp = !_isSignUp;
      _localError = null;
      _confirmPasswordController.clear();
    });
    context.read<AuthBloc>().add(AuthErrorCleared());
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_isSignUp) {
      if (password != _confirmPasswordController.text) {
        setState(() => _localError = 'Passwords do not match.');
        return;
      }
      setState(() => _localError = null);
      context.read<AuthBloc>().add(
        AuthSignUpRequested(email: email, password: password),
      );
      return;
    }

    setState(() => _localError = null);
    context.read<AuthBloc>().add(
      AuthLoginRequested(email: email, password: password),
    );
  }

  void _comingSoon(String provider) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$provider sign-in isn’t connected yet.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            final error =
                _localError ?? (state is AuthFailure ? state.error : null);

            return Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.asset(
                            'assets/images/signin_balls.png',
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          _isSignUp ? 'Create account' : 'Welcome back',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isSignUp
                              ? 'Sign up to get started.'
                              : 'Sign in to continue.',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Pallete.hintColor,
                          ),
                        ),
                        const SizedBox(height: 28),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          child: error == null
                              ? const SizedBox(width: double.infinity)
                              : _ErrorBanner(message: error),
                        ),
                        LoginField(
                          hintText: 'Email',
                          icon: Icons.mail_outline_rounded,
                          controller: _emailController,
                          enabled: !isLoading,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          onSubmitted: (_) => _passwordFocus.requestFocus(),
                        ),
                        const SizedBox(height: 16),
                        LoginField(
                          hintText: 'Password',
                          icon: Icons.lock_outline_rounded,
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          isPassword: true,
                          enabled: !isLoading,
                          textInputAction: _isSignUp
                              ? TextInputAction.next
                              : TextInputAction.done,
                          autofillHints: [
                            _isSignUp
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          onSubmitted: (_) {
                            if (_isSignUp) {
                              _confirmPasswordFocus.requestFocus();
                            } else {
                              _submit();
                            }
                          },
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          child: _isSignUp
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: LoginField(
                                    hintText: 'Confirm password',
                                    icon: Icons.lock_outline_rounded,
                                    controller: _confirmPasswordController,
                                    focusNode: _confirmPasswordFocus,
                                    isPassword: true,
                                    enabled: !isLoading,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: const [
                                      AutofillHints.newPassword,
                                    ],
                                    onSubmitted: (_) => _submit(),
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                        const SizedBox(height: 24),
                        GradientButton(
                          label: _isSignUp ? 'Sign up' : 'Sign in',
                          isLoading: isLoading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextButton(
                            onPressed: isLoading ? null : _toggleMode,
                            style: TextButton.styleFrom(
                              foregroundColor: Pallete.hintColor,
                            ),
                            child: Text.rich(
                              TextSpan(
                                text: _isSignUp
                                    ? 'Already have an account? '
                                    : "Don't have an account? ",
                                children: [
                                  TextSpan(
                                    text: _isSignUp ? 'Sign in' : 'Sign up',
                                    style: const TextStyle(
                                      color: Pallete.gradient2,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: Pallete.borderColor,
                                thickness: 1.5,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'or continue with',
                                style: TextStyle(color: Pallete.hintColor),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: Pallete.borderColor,
                                thickness: 1.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: SocialButton(
                                iconPath: 'assets/svgs/g_logo.svg',
                                label: 'Google',
                                onPressed: isLoading
                                    ? null
                                    : () => _comingSoon('Google'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SocialButton(
                                iconPath: 'assets/svgs/f_logo.svg',
                                label: 'Facebook',
                                onPressed: isLoading
                                    ? null
                                    : () => _comingSoon('Facebook'),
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
          },
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Pallete.errorBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Pallete.errorColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline,
              color: Pallete.errorColor,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Pallete.errorColor,
                  fontSize: 14,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
