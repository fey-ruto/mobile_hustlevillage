import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../navigation/app_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  late AnimationController _fadeController;
  late AnimationController _slideController;

  late Animation<double>  _fadeAnim;
  late Animation<Offset>  _taglineSlide;
  late Animation<Offset>  _titleSlide;
  late Animation<Offset>  _subtitleSlide;
  late Animation<Offset>  _avatarSlide;
  late Animation<Offset>  _buttonSlide;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 400),
    );

    _slideController = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnim = CurvedAnimation(
      parent: _fadeController,
      curve:  Curves.easeIn,
    );

    _taglineSlide = _buildSlide(0.0, 0.18);
    _titleSlide   = _buildSlide(0.1, 0.45);
    _subtitleSlide= _buildSlide(0.25, 0.6);
    _avatarSlide  = _buildSlide(0.4, 0.75);
    _buttonSlide  = _buildSlide(0.55, 1.0);

    _fadeController.forward();
    _slideController.forward();
  }

  Animation<Offset> _buildSlide(double begin, double end) {
    return Tween<Offset>(
      begin: const Offset(0, 0.4),
      end:   Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve:  Interval(begin, end, curve: Curves.easeOutCubic),
    ));
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.orange,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Column(
          children: [

            // ── Hero Section ─────────────────────────────────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                color: AppColors.orange,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.screenPadding + 4,
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const SizedBox(height: AppSizes.xxl),

                      // Logo
                      SlideTransition(
                        position: _taglineSlide,
                        child: const _LogoText(),
                      ),

                      const SizedBox(height: AppSizes.xxl),

                      // Tagline pill
                      SlideTransition(
                        position: _taglineSlide,
                        child: const _TaglinePill(),
                      ),

                      const SizedBox(height: AppSizes.lg),

                      // Hero headline
                      SlideTransition(
                        position: _titleSlide,
                        child: const _HeroHeadline(),
                      ),

                      const SizedBox(height: AppSizes.lg),

                      // Subtitle
                      SlideTransition(
                        position: _subtitleSlide,
                        child: const Text(
                          AppStrings.splashSubtitle,
                          style: TextStyle(
                            fontSize:  AppSizes.fontBase,
                            color:     Colors.white70,
                            height:    1.55,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.xxl),

                      // Avatar stack + count
                      SlideTransition(
                        position: _avatarSlide,
                        child: const _AvatarRow(),
                      ),

                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),

            // ── Bottom Buttons ───────────────────────────────────────────
            SlideTransition(
              position: _buttonSlide,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.xxxl),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(
                  AppSizes.screenPadding,
                  AppSizes.xl,
                  AppSizes.screenPadding,
                  MediaQuery.of(context).padding.bottom + AppSizes.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // Join button
                    ElevatedButton(
                      onPressed: () => context.push(AppRoutes.register),
                      child: const Text(AppStrings.joinBtn),
                    ),

                    const SizedBox(height: AppSizes.md),

                    // Sign In button
                    OutlinedButton(
                      onPressed: () => context.push(AppRoutes.signIn),
                      child: const Text(AppStrings.signInBtn),
                    ),

                    const SizedBox(height: AppSizes.lg),

                    // Footer note
                    const Text(
                      AppStrings.splashCount,
                      style: TextStyle(
                        fontSize: AppSizes.fontSm,
                        color:    AppColors.textMuted,
                      ),
                    ),
                  ],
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

class _LogoText extends StatelessWidget {
  const _LogoText();

  @override
  Widget build(BuildContext context) {
    return const Text(
      AppStrings.appName,
      style: TextStyle(
        fontSize:   AppSizes.fontXl,
        fontWeight: FontWeight.w900,
        color:      Colors.white,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _TaglinePill extends StatelessWidget {
  const _TaglinePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.lg,
        vertical:   AppSizes.xs + 2,
      ),
      decoration: const BoxDecoration(
        color:        Colors.white24,
        borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusFull)),
      ),
      child: const Text(
        AppStrings.appTagline,
        style: TextStyle(
          fontSize:   AppSizes.fontSm,
          fontWeight: FontWeight.w700,
          color:      Colors.white,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _HeroHeadline extends StatelessWidget {
  const _HeroHeadline();

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: const TextSpan(
        style: TextStyle(
          fontSize:   38,
          fontWeight: FontWeight.w900,
          height:     1.15,
        ),
        children: [
          TextSpan(
            text:  'Your ',
            style: TextStyle(color: Colors.white),
          ),
          TextSpan(
            text:  'Campus,\n',
            style: TextStyle(color: AppColors.green),
          ),
          TextSpan(
            text:  'Your Hustle,\nYour ',
            style: TextStyle(color: Colors.white),
          ),
          TextSpan(
            text:  'Village',
            style: TextStyle(color: AppColors.green),
          ),
        ],
      ),
    );
  }
}

class _AvatarRow extends StatelessWidget {
  const _AvatarRow();

  static const List<Map<String, dynamic>> _avatars = [
    {'initials': 'FF', 'color': Color(0xFF2d6bc4)},
    {'initials': 'RK', 'color': Color(0xFF6c5ce7)},
    {'initials': 'JM', 'color': Color(0xFF1B5E35)},
    {'initials': '+3', 'color': Color(0xFFB86800)},
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [

        // Stacked avatars
        SizedBox(
          width:  (_avatars.length * 28) + 12.0,
          height: 36,
          child: Stack(
            children: List.generate(_avatars.length, (i) {
              final av = _avatars[i];
              return Positioned(
                left: i * 26.0,
                child: Container(
                  width:  36,
                  height: 36,
                  decoration: BoxDecoration(
                    color:  av['color'] as Color,
                    shape:  BoxShape.circle,
                    border: Border.all(
                      color: AppColors.orange,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      av['initials'] as String,
                      style: const TextStyle(
                        fontSize:   9,
                        fontWeight: FontWeight.w800,
                        color:      Colors.white,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        const SizedBox(width: AppSizes.md),

        // Count text
        const Text(
          AppStrings.splashCount,
          style: TextStyle(
            fontSize:   AppSizes.fontSm,
            color:      Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
