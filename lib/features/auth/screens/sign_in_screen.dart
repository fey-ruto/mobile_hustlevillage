import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../navigation/app_router.dart';
import '../../../services/auth_service.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with SingleTickerProviderStateMixin {

  final _formKey            = GlobalKey<FormState>();
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading       = false;

  late AnimationController _animController;
  late Animation<Offset>   _cardSlide;
  late Animation<double>   _cardFade;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 700),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end:   Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve:  Curves.easeOutCubic,
    ));
    _cardFade = CurvedAnimation(
      parent: _animController,
      curve:  Curves.easeIn,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Firebase Sign In ──────────────────────────────────────────────────────
  void _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final authService = AuthService();
      final credential  = await authService.signIn(
        email:    _emailController.text,
        password: _passwordController.text,
      );
      final userData = await authService.getUserData(credential.user!.uid);
      if (!mounted) return;
      setState(() => _isLoading = false);
      final role = userData?['role'] as String? ?? 'buyer';
      if (role == 'admin') {
        context.go(AppRoutes.adminDashboard);
      } else if (role == 'hustler') {
        context.go(AppRoutes.hustlerDashboard);
      } else {
        context.go(AppRoutes.home);
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError(_friendlyError(e.code));
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('Something went wrong. Please try again.');
    }
  }

  // ── Forgot Password ───────────────────────────────────────────────────────
  void _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showError('Enter your email address above first.');
      return;
    }
    try {
      await AuthService().resetPassword(email);
      if (!mounted) return;
      _showSuccess('Password reset email sent to $email');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showError(_friendlyError(e.code));
    }
  }

  // ── Friendly error messages ───────────────────────────────────────────────
  String _friendlyError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      default:
        return 'Sign in failed. Please check your details and try again.';
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize:   AppSizes.fontMd,
          ),
        ),
        backgroundColor: AppColors.error,
        behavior:        SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppSizes.radiusMd),
          ),
        ),
        margin: const EdgeInsets.all(AppSizes.lg),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize:   AppSizes.fontMd,
          ),
        ),
        backgroundColor: AppColors.green,
        behavior:        SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppSizes.radiusMd),
          ),
        ),
        margin: const EdgeInsets.all(AppSizes.lg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Top Bar ───────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.screenPadding,
                    vertical:   AppSizes.lg,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width:  38,
                          height: 38,
                          decoration: BoxDecoration(
                            color:        AppColors.backgroundCard,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusMd,
                            ),
                            border: Border.all(
                              color: AppColors.border,
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size:  AppSizes.iconSm,
                            color: AppColors.green,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      const Text(
                        AppStrings.appName,
                        style: TextStyle(
                          fontSize:   AppSizes.fontLg,
                          fontWeight: FontWeight.w900,
                          color:      AppColors.orange,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // ── Sign In Card ──────────────────────────────────────────
                SlideTransition(
                  position: _cardSlide,
                  child: FadeTransition(
                    opacity: _cardFade,
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSizes.screenPadding,
                      ),
                      decoration: BoxDecoration(
                        color:        AppColors.backgroundCard,
                        borderRadius: BorderRadius.circular(AppSizes.radiusXl),
                        border: Border.all(
                          color: AppColors.border,
                          width: .5,
                        ),
                      ),
                      padding: const EdgeInsets.all(AppSizes.xl),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // Title
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize:   AppSizes.fontXl,
                                  fontWeight: FontWeight.w900,
                                  color:      AppColors.green,
                                ),
                                children: [
                                  TextSpan(text: AppStrings.welcomeBack),
                                  TextSpan(text: ' '),
                                  TextSpan(
                                    text: AppStrings.appName,
                                    style: TextStyle(color: AppColors.orange),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: AppSizes.xs),

                            const Text(
                              AppStrings.signInSubtitle,
                              style: TextStyle(
                                fontSize: AppSizes.fontMd,
                                color:    AppColors.textMuted,
                              ),
                            ),

                            const SizedBox(height: AppSizes.xl),

                            // Email field
                            const _FieldLabel(label: AppStrings.emailLabel),
                            const SizedBox(height: AppSizes.xs),
                            TextFormField(
                              controller:      _emailController,
                              keyboardType:    TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              style: const TextStyle(
                                fontSize: AppSizes.fontBase,
                                color:    AppColors.textBody,
                              ),
                              decoration: const InputDecoration(
                                hintText:   AppStrings.emailHint,
                                prefixIcon: Icon(
                                  Icons.mail_outline_rounded,
                                  color: AppColors.textMuted,
                                  size:  AppSizes.iconMd,
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Please enter your email';
                                if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email address (e.g. name@mail.com)';
                                return null;
                              },
                            ),

                            const SizedBox(height: AppSizes.md),

                            // Password field
                            const _FieldLabel(label: AppStrings.passwordLabel),
                            const SizedBox(height: AppSizes.xs),
                            TextFormField(
                              controller:      _passwordController,
                              obscureText:     _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _handleSignIn(),
                              style: const TextStyle(
                                fontSize: AppSizes.fontBase,
                                color:    AppColors.textBody,
                              ),
                              decoration: InputDecoration(
                                hintText:   AppStrings.passwordHint,
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                  color: AppColors.textMuted,
                                  size:  AppSizes.iconMd,
                                ),
                                suffixIcon: GestureDetector(
                                  onTap: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  child: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppColors.textMuted,
                                    size:  AppSizes.iconMd,
                                  ),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Please enter your password';
                                if (v.length < 6) return 'Password must be at least 6 characters';
                                return null;
                              },
                            ),

                            // Forgot password
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _handleForgotPassword,
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSizes.sm,
                                  ),
                                ),
                                child: const Text(
                                  AppStrings.forgotPassword,
                                  style: TextStyle(
                                    fontSize:   AppSizes.fontSm,
                                    color:      AppColors.orange,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: AppSizes.xs),

                            // Sign In button
                            _isLoading
                                ? const _LoadingButton()
                                : ElevatedButton(
                                    onPressed: _handleSignIn,
                                    child: const Text(AppStrings.signInBtn),
                                  ),

                            const SizedBox(height: AppSizes.lg),

                            // Divider
                            const _OrDivider(),

                            const SizedBox(height: AppSizes.lg),

                            // Google button
                            OutlinedButton.icon(
                              onPressed: () {},
                              icon: Container(
                                width:  20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.orangeLight,
                                ),
                                child: const Center(
                                  child: Text(
                                    'G',
                                    style: TextStyle(
                                      fontSize:   10,
                                      fontWeight: FontWeight.w900,
                                      color:      AppColors.orange,
                                    ),
                                  ),
                                ),
                              ),
                              label: const Text(AppStrings.googleBtn),
                            ),

                            const SizedBox(height: AppSizes.lg),

                            // Sign up link
                            Center(
                              child: GestureDetector(
                                onTap: () => context.push(AppRoutes.register),
                                child: RichText(
                                  text: const TextSpan(
                                    style: TextStyle(
                                      fontSize: AppSizes.fontSm,
                                      color:    AppColors.textMuted,
                                    ),
                                    children: [
                                      TextSpan(text: AppStrings.noAccount),
                                      TextSpan(
                                        text: AppStrings.signUpLink,
                                        style: TextStyle(
                                          color:      AppColors.orange,
                                          fontWeight: FontWeight.w700,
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
                  ),
                ),

                const Spacer(),
                const SizedBox(height: AppSizes.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sub Widgets ───────────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize:   AppSizes.fontSm,
        fontWeight: FontWeight.w700,
        color:      AppColors.textBody,
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Divider(color: AppColors.border, thickness: .5),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.md),
          child: Text(
            AppStrings.orContinueWith,
            style: TextStyle(
              fontSize: AppSizes.fontSm,
              color:    AppColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Divider(color: AppColors.border, thickness: .5),
        ),
      ],
    );
  }
}

class _LoadingButton extends StatelessWidget {
  const _LoadingButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width:  double.infinity,
      height: AppSizes.buttonHeight,
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: const Center(
        child: SizedBox(
          width:  22,
          height: 22,
          child:  CircularProgressIndicator(
            strokeWidth: 2.5,
            color:       Colors.white,
          ),
        ),
      ),
    );
  }
}