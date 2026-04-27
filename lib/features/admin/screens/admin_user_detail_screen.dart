import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/user_model.dart';
import '../../../services/firestore_service.dart';

class AdminUserDetailScreen extends StatefulWidget {
  const AdminUserDetailScreen({super.key, required this.userId});
  final String userId;

  @override
  State<AdminUserDetailScreen> createState() =>
      _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends State<AdminUserDetailScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _animController;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve:  Curves.easeIn,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end:   Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve:  Curves.easeOutCubic,
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: FirestoreService().streamUser(widget.userId),
      builder: (context, snapshot) {
        final user = snapshot.data;
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [

              // ── Scrollable Content ────────────────────────────────────────
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [

                    // ── Green Top Bar ───────────────────────────────────────
                    Container(
                      color:   AppColors.green,
                      padding: EdgeInsets.fromLTRB(
                        AppSizes.screenPadding,
                        MediaQuery.of(context).padding.top + AppSizes.sm,
                        AppSizes.screenPadding,
                        AppSizes.xl,
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => context.pop(),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white70,
                              size:  AppSizes.iconMd,
                            ),
                          ),
                          const SizedBox(width: AppSizes.md),
                          const Expanded(
                            child: Text(
                              AppStrings.userDetail,
                              style: TextStyle(
                                fontSize:   AppSizes.fontLg,
                                fontWeight: FontWeight.w900,
                                color:      Colors.white,
                              ),
                            ),
                          ),
                          if (user != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.md,
                                vertical:   AppSizes.xs,
                              ),
                              decoration: BoxDecoration(
                                color:        Colors.white24,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusFull,
                                ),
                              ),
                              child: Text(
                                user.isHustler ? 'Hustler' : 'Buyer',
                                style: const TextStyle(
                                  fontSize:   AppSizes.fontXs,
                                  fontWeight: FontWeight.w700,
                                  color:      Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // ── Body ─────────────────────────────────────────────────
                    if (isLoading)
                      const SizedBox(
                        height: 300,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.green,
                          ),
                        ),
                      )
                    else if (user == null)
                      const SizedBox(
                        height: 300,
                        child: Center(
                          child: Text(
                            'User not found',
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                        ),
                      )
                    else
                      FadeTransition(
                        opacity: _fadeAnim,
                        child: SlideTransition(
                          position: _slideAnim,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSizes.screenPadding),
                            child: Column(
                              children: [

                                // ── Profile Card ────────────────────────
                                Container(
                                  width:   double.infinity,
                                  padding: const EdgeInsets.all(AppSizes.lg),
                                  decoration: BoxDecoration(
                                    color:        AppColors.backgroundCard,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusLg,
                                    ),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: .5,
                                    ),
                                  ),
                                  child: Column(
                                    children: [

                                      // Avatar
                                      Container(
                                        width:  64,
                                        height: 64,
                                        decoration: const BoxDecoration(
                                          color: AppColors.orange,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            user.initials,
                                            style: const TextStyle(
                                              fontSize:   22,
                                              fontWeight: FontWeight.w900,
                                              color:      Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: AppSizes.md),

                                      // Name
                                      Text(
                                        user.fullName,
                                        style: const TextStyle(
                                          fontSize:   AppSizes.fontXl,
                                          fontWeight: FontWeight.w900,
                                          color:      AppColors.green,
                                        ),
                                      ),

                                      const SizedBox(height: AppSizes.xs),

                                      // Meta
                                      Text(
                                        user.university.isNotEmpty
                                            ? user.university
                                            : 'Unknown University',
                                        style: const TextStyle(
                                          fontSize: AppSizes.fontSm,
                                          color:    AppColors.textMuted,
                                        ),
                                      ),

                                      const SizedBox(height: AppSizes.md),

                                      // Status pills
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (user.verified)
                                            const _StatusPill(
                                              label: '✓ Verified',
                                              color: AppColors.successBg,
                                              textColor: AppColors.success,
                                            ),
                                          const SizedBox(width: AppSizes.xs),
                                          const _StatusPill(
                                            label: 'Active',
                                            color: AppColors.orangeLight,
                                            textColor: AppColors.orange,
                                          ),
                                          const SizedBox(width: AppSizes.xs),
                                          _StatusPill(
                                            label: user.isHustler
                                                ? 'Hustler'
                                                : 'Buyer',
                                            color: AppColors.infoBg,
                                            textColor: AppColors.info,
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: AppSizes.lg),

                                      // Stats row
                                      const Divider(
                                        color:     AppColors.borderLight,
                                        thickness: .5,
                                      ),
                                      const SizedBox(height: AppSizes.md),

                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          _ProfileStat(
                                            value: '${user.services}',
                                            label: 'Services',
                                          ),
                                          _VerticalDivider(),
                                          _ProfileStat(
                                            value: '${user.completed}',
                                            label: 'Orders',
                                          ),
                                          _VerticalDivider(),
                                          _ProfileStat(
                                            value: user.rating
                                                .toStringAsFixed(1),
                                            label: 'Rating',
                                          ),
                                          _VerticalDivider(),
                                          _ProfileStat(
                                            value:
                                                '${AppStrings.currency}'
                                                '${user.earned.toStringAsFixed(0)}',
                                            label: 'Earned',
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: AppSizes.md),

                                      // Contact info
                                      const Divider(
                                        color:     AppColors.borderLight,
                                        thickness: .5,
                                      ),
                                      const SizedBox(height: AppSizes.md),

                                      _ContactRow(
                                        icon:  Icons.mail_outline_rounded,
                                        value: user.email,
                                      ),
                                      const SizedBox(height: AppSizes.xs),
                                      _ContactRow(
                                        icon:  Icons.phone_outlined,
                                        value: user.phone.isNotEmpty
                                            ? user.phone
                                            : 'No phone',
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: AppSizes.md),

                                // ── Admin Actions ────────────────────────
                                const _SectionTitle(title: 'Admin Actions'),
                                const SizedBox(height: AppSizes.sm),

                                GridView.count(
                                  crossAxisCount:   2,
                                  shrinkWrap:       true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  crossAxisSpacing: AppSizes.sm,
                                  mainAxisSpacing:  AppSizes.sm,
                                  childAspectRatio: 2.5,
                                  children: [
                                    _ActionButton(
                                      icon:      Icons.verified_outlined,
                                      label:     AppStrings.verifyUser,
                                      color:     AppColors.successBg,
                                      textColor: AppColors.success,
                                      onTap: () async {
                                        await FirestoreService()
                                            .verifyUser(user.uid);
                                        _showActionSnack(
                                          'User verified successfully',
                                          AppColors.success,
                                        );
                                      },
                                    ),
                                    _ActionButton(
                                      icon:      Icons.warning_amber_rounded,
                                      label:     AppStrings.sendWarning,
                                      color:     AppColors.warningBg,
                                      textColor: AppColors.warning,
                                      onTap: () => _showActionSnack(
                                        'Warning sent to ${user.fullName}',
                                        AppColors.warning,
                                      ),
                                    ),
                                    _ActionButton(
                                      icon:      Icons.list_alt_rounded,
                                      label:     AppStrings.viewServices,
                                      color:     AppColors.infoBg,
                                      textColor: AppColors.info,
                                      onTap:     () {},
                                    ),
                                    _ActionButton(
                                      icon:      Icons.block_rounded,
                                      label:     AppStrings.banUser,
                                      color:     AppColors.errorBg,
                                      textColor: AppColors.error,
                                      onTap: () => _showBanDialog(
                                        user.fullName,
                                        user.uid,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: AppSizes.lg),

                                // ── Activity Log placeholder ─────────────
                                const _SectionTitle(title: 'Activity Log'),
                                const SizedBox(height: AppSizes.sm),

                                Container(
                                  width:   double.infinity,
                                  padding: const EdgeInsets.all(AppSizes.lg),
                                  decoration: BoxDecoration(
                                    color:        AppColors.backgroundCard,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusLg,
                                    ),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: .5,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Activity log coming soon',
                                      style: TextStyle(
                                        fontSize: AppSizes.fontSm,
                                        color:    AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ),

                                // Bottom padding for fixed button
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // ── Fixed Bottom Button ───────────────────────────────────────
              Positioned(
                bottom: 0,
                left:   0,
                right:  0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    AppSizes.screenPadding,
                    AppSizes.md,
                    AppSizes.screenPadding,
                    MediaQuery.of(context).padding.bottom + AppSizes.md,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.backgroundCard,
                    border: Border(
                      top: BorderSide(
                        color: AppColors.border,
                        width: .5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.pop(),
                          child: const Text('Go Back'),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: user == null
                              ? null
                              : () => _showActionSnack(
                                    'Message sent to ${user.fullName}',
                                    AppColors.green,
                                  ),
                          child: const Text('Message User'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showBanDialog(String name, String uid) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        ),
        title: Text(
          'Ban $name?',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color:      AppColors.green,
          ),
        ),
        content: Text(
          'This will prevent $name from '
          'accessing Hustle Village. This action can be reversed.',
          style: const TextStyle(
            fontSize: AppSizes.fontBase,
            color:    AppColors.textMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await FirestoreService().banUser(uid);
              _showActionSnack('$name has been banned', AppColors.error);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Ban User'),
          ),
        ],
      ),
    );
  }

  void _showActionSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: color,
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
}

// ── Sub Widgets ───────────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color  color;
  final Color  textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical:   AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color:        color,
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize:   AppSizes.fontXs,
          fontWeight: FontWeight.w700,
          color:      textColor,
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize:   AppSizes.fontLg,
            fontWeight: FontWeight.w900,
            color:      AppColors.green,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: AppSizes.fontXs,
            color:    AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width:  .5,
      height: 36,
      color:  AppColors.border,
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.value});
  final IconData icon;
  final String   value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: AppSizes.iconSm, color: AppColors.textMuted),
        const SizedBox(width: AppSizes.sm),
        Text(
          value,
          style: const TextStyle(
            fontSize: AppSizes.fontSm,
            color:    AppColors.textBody,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize:   AppSizes.fontLg,
          fontWeight: FontWeight.w900,
          color:      AppColors.green,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  final IconData   icon;
  final String     label;
  final Color      color;
  final Color      textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color:        color,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: AppSizes.iconMd, color: textColor),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize:   AppSizes.fontXs,
                fontWeight: FontWeight.w800,
                color:      textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
