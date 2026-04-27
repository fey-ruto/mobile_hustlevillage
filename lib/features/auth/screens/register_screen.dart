import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../navigation/app_router.dart';
import '../../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {

  final _formKey               = GlobalKey<FormState>();
  final _firstNameController   = TextEditingController();
  final _lastNameController    = TextEditingController();
  final _emailController       = TextEditingController();
  final _passwordController    = TextEditingController();
  final _confirmController     = TextEditingController();
  final _phoneController       = TextEditingController();
  final _universityController  = TextEditingController();

  bool   _obscurePassword = true;
  bool   _obscureConfirm  = true;
  bool   _agreedToTerms   = false;
  bool   _isLoading       = false;
  String _selectedRole    = 'buyer';

  late AnimationController _animController;
  late Animation<Offset>   _slideAnim;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 700),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end:   Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve:  Curves.easeOutCubic,
    ));
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve:  Curves.easeIn,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _phoneController.dispose();
    _universityController.dispose();
    super.dispose();
  }

  // ── Firebase Register ─────────────────────────────────────────────────────
  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      _showSnack(
        'Please agree to the Terms and Conditions to continue.',
        isError: false,
      );
      return;
    }
    setState(() => _isLoading = true);

    try {
      final authService = AuthService();
      await authService.register(
        firstName:  _firstNameController.text.trim(),
        lastName:   _lastNameController.text.trim(),
        email:      _emailController.text.trim(),
        password:   _passwordController.text,
        role:       _selectedRole,
        phone:      _phoneController.text.trim(),
        university: _universityController.text.trim(),
      );
      if (!mounted) return;
      if (_selectedRole == 'hustler') {
        context.go(AppRoutes.hustlerDashboard);
      } else {
        context.go(AppRoutes.home);
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack(_friendlyError(e.code), isError: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack('Something went wrong. Please try again.', isError: true);
    }
  }

  // ── Friendly error messages ───────────────────────────────────────────────
  String _friendlyError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email registration is not enabled. Contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      default:
        return 'Registration failed. Please check your details and try again.';
    }
  }

  void _showSnack(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize:   AppSizes.fontMd,
          ),
        ),
        backgroundColor: isError ? AppColors.error : AppColors.green,
        behavior:        SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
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
        child: Column(
          children: [

            // ── Top Bar ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.screenPadding,
                vertical:   AppSizes.md,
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
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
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

            // ── Scrollable Form ───────────────────────────────────────────
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.screenPadding,
                      vertical:   AppSizes.sm,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // Heading
                          const Text(
                            AppStrings.createAccount,
                            style: TextStyle(
                              fontSize:   AppSizes.fontXxl,
                              fontWeight: FontWeight.w900,
                              color:      AppColors.green,
                            ),
                          ),
                          const SizedBox(height: AppSizes.xs),
                          const Text(
                            AppStrings.registerSub,
                            style: TextStyle(
                              fontSize: AppSizes.fontMd,
                              color:    AppColors.textMuted,
                            ),
                          ),

                          const SizedBox(height: AppSizes.xl),

                          // ── Name Row ──────────────────────────────────────
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const _FieldLabel(
                                      label: AppStrings.firstNameLabel,
                                    ),
                                    const SizedBox(height: AppSizes.xs),
                                    TextFormField(
                                      controller:        _firstNameController,
                                      textInputAction:   TextInputAction.next,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      decoration: const InputDecoration(
                                        hintText: 'John',
                                      ),
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) return 'First name is required';
                                        if (v.trim().length < 2) return 'Must be at least 2 characters';
                                        if (!RegExp(r"^[a-zA-Z\s'-]+$").hasMatch(v.trim())) return 'Letters only — no numbers or symbols';
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSizes.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const _FieldLabel(
                                      label: AppStrings.lastNameLabel,
                                    ),
                                    const SizedBox(height: AppSizes.xs),
                                    TextFormField(
                                      controller:        _lastNameController,
                                      textInputAction:   TextInputAction.next,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      decoration: const InputDecoration(
                                        hintText: 'Doe',
                                      ),
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) return 'Last name is required';
                                        if (v.trim().length < 2) return 'Must be at least 2 characters';
                                        if (!RegExp(r"^[a-zA-Z\s'-]+$").hasMatch(v.trim())) return 'Letters only — no numbers or symbols';
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: AppSizes.md),

                          // ── Email ─────────────────────────────────────────
                          const _FieldLabel(label: AppStrings.emailLabel),
                          const SizedBox(height: AppSizes.xs),
                          TextFormField(
                            controller:      _emailController,
                            keyboardType:    TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              hintText:   AppStrings.emailHint,
                              prefixIcon: Icon(
                                Icons.mail_outline_rounded,
                                color: AppColors.textMuted,
                                size:  AppSizes.iconMd,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!v.contains('@') || !v.contains('.')) {
                                return 'Enter a valid email address';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: AppSizes.md),

                          // ── Password ──────────────────────────────────────
                          const _FieldLabel(label: AppStrings.passwordLabel),
                          const SizedBox(height: AppSizes.xs),
                          TextFormField(
                            controller:      _passwordController,
                            obscureText:     _obscurePassword,
                            textInputAction: TextInputAction.next,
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
                              if (v == null || v.isEmpty) {
                                return 'Please enter a password';
                              }
                              if (v.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: AppSizes.md),

                          // ── Confirm Password ──────────────────────────────
                          const _FieldLabel(label: 'Confirm Password'),
                          const SizedBox(height: AppSizes.xs),
                          TextFormField(
                            controller:      _confirmController,
                            obscureText:     _obscureConfirm,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText:   'Confirm your password',
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                                color: AppColors.textMuted,
                                size:  AppSizes.iconMd,
                              ),
                              suffixIcon: GestureDetector(
                                onTap: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                                child: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.textMuted,
                                  size:  AppSizes.iconMd,
                                ),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Please confirm your password';
                              }
                              if (v != _passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: AppSizes.md),

                          // ── Phone ─────────────────────────────────────────
                          const _FieldLabel(label: AppStrings.phoneLabel),
                          const SizedBox(height: AppSizes.xs),
                          TextFormField(
                            controller:      _phoneController,
                            keyboardType:    TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              hintText:   AppStrings.phoneHint,
                              prefixIcon: Icon(
                                Icons.phone_outlined,
                                color: AppColors.textMuted,
                                size:  AppSizes.iconMd,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Phone number is required';
                              final digits = v.trim().replaceAll(RegExp(r'[\s\-()]'), '');
                              if (RegExp(r'^\+233\d{9}$').hasMatch(digits)) return null;
                              if (RegExp(r'^0\d{9}$').hasMatch(digits)) return null;
                              return 'Enter a valid Ghana number (e.g. 0241234567 or +233241234567)';
                            },
                          ),

                          const SizedBox(height: AppSizes.md),

                          // ── University ────────────────────────────────────
                          const _FieldLabel(label: 'University'),
                          const SizedBox(height: AppSizes.xs),
                          TextFormField(
                            controller:        _universityController,
                            textInputAction:   TextInputAction.done,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              hintText:   'e.g. Ashesi University',
                              prefixIcon: Icon(
                                Icons.school_outlined,
                                color: AppColors.textMuted,
                                size:  AppSizes.iconMd,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Please enter your university';
                              if (v.trim().length < 3) return 'Enter your full university name';
                              return null;
                            },
                          ),

                          const SizedBox(height: AppSizes.xl),

                          // ── Role Selector ─────────────────────────────────
                          const Text(
                            AppStrings.iWantTo,
                            style: TextStyle(
                              fontSize:   AppSizes.fontBase,
                              fontWeight: FontWeight.w800,
                              color:      AppColors.green,
                            ),
                          ),
                          const SizedBox(height: AppSizes.md),
                          Row(
                            children: [
                              Expanded(
                                child: _RoleCard(
                                  icon:     '🛒',
                                  title:    AppStrings.findServices,
                                  subtitle: AppStrings.buyer,
                                  selected: _selectedRole == 'buyer',
                                  onTap: () =>
                                      setState(() => _selectedRole = 'buyer'),
                                ),
                              ),
                              const SizedBox(width: AppSizes.md),
                              Expanded(
                                child: _RoleCard(
                                  icon:     '💼',
                                  title:    AppStrings.offerServices,
                                  subtitle: AppStrings.hustler,
                                  selected: _selectedRole == 'hustler',
                                  onTap: () =>
                                      setState(() => _selectedRole = 'hustler'),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: AppSizes.xl),

                          // ── Terms Checkbox ────────────────────────────────
                          GestureDetector(
                            onTap: () => setState(
                              () => _agreedToTerms = !_agreedToTerms,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width:  22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: _agreedToTerms
                                        ? AppColors.orange
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusSm,
                                    ),
                                    border: Border.all(
                                      color: _agreedToTerms
                                          ? AppColors.orange
                                          : AppColors.border,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: _agreedToTerms
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size:  14,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: AppSizes.sm),
                                Expanded(
                                  child: RichText(
                                    text: const TextSpan(
                                      style: TextStyle(
                                        fontSize: AppSizes.fontSm,
                                        color:    AppColors.textMuted,
                                      ),
                                      children: [
                                        TextSpan(text: AppStrings.agreeTerms),
                                        TextSpan(
                                          text: AppStrings.termsLink,
                                          style: TextStyle(
                                            color:      AppColors.orange,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: AppSizes.xl),

                          // ── Create Account Button ─────────────────────────
                          _isLoading
                              ? const _LoadingButton()
                              : ElevatedButton(
                                  onPressed: _handleRegister,
                                  child: const Text(
                                    AppStrings.createAccountBtn,
                                  ),
                                ),

                          const SizedBox(height: AppSizes.lg),

                          // ── Sign in link ──────────────────────────────────
                          Center(
                            child: GestureDetector(
                              onTap: () => context.push(AppRoutes.signIn),
                              child: RichText(
                                text: const TextSpan(
                                  style: TextStyle(
                                    fontSize: AppSizes.fontSm,
                                    color:    AppColors.textMuted,
                                  ),
                                  children: [
                                    TextSpan(text: AppStrings.hasAccount),
                                    TextSpan(
                                      text: AppStrings.signInBtn,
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

                          const SizedBox(height: AppSizes.xxl),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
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

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String     icon;
  final String     title;
  final String     subtitle;
  final bool       selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding:  const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.orangeLight
              : AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: selected ? AppColors.orange : AppColors.border,
            width: selected ? 2.0 : 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: AppSizes.xs),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize:   AppSizes.fontSm,
                fontWeight: FontWeight.w800,
                color: selected ? AppColors.orange : AppColors.green,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: AppSizes.fontXs,
                color:    AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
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