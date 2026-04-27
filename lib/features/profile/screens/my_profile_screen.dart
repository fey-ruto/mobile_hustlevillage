import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../models/order_model.dart';
import '../../../models/review_model.dart';
import '../../../models/user_model.dart';
import '../../../navigation/app_router.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';

class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<UserModel?>(
        stream: FirestoreService().streamUser(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            );
          }

          final user       = snapshot.data;
          final fullName   = user?.fullName   ?? 'User';
          final email      = user?.email      ?? '';
          final phone      = user?.phone      ?? '';
          final role       = user?.role       ?? 'buyer';
          final university = user?.university ?? '';
          final rating     = user?.rating     ?? 0.0;
          final reviews    = user?.reviews    ?? 0;
          final services   = user?.services   ?? 0;
          final completed  = user?.completed  ?? 0;
          final earned     = user?.earned     ?? 0.0;
          final verified   = user?.verified   ?? false;

          final parts    = fullName.trim().split(' ');
          final initials = parts.length >= 2
              ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
              : fullName.isNotEmpty
                  ? fullName[0].toUpperCase()
                  : 'U';

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [

                // ── Banner ──────────────────────────────────────────────
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 140,
                      width:  double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.green, AppColors.greenMid],
                          begin:  Alignment.topLeft,
                          end:    Alignment.bottomRight,
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.screenPadding,
                          vertical:   AppSizes.sm,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => context.pop(),
                              child: Container(
                                width:  38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color:  Colors.white24,
                                  shape:  BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white38,
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Colors.white,
                                  size:  AppSizes.iconSm,
                                ),
                              ),
                            ),
                            const Text(
                              'My Profile',
                              style: TextStyle(
                                fontSize:   AppSizes.fontLg,
                                fontWeight: FontWeight.w900,
                                color:      Colors.white,
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                await AuthService().signOut();
                                if (context.mounted) {
                                  context.go(AppRoutes.splash);
                                }
                              },
                              child: Container(
                                width:  38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color:  Colors.white24,
                                  shape:  BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white38,
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.logout_rounded,
                                  color: Colors.white,
                                  size:  AppSizes.iconSm,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -40,
                      left:   0,
                      right:  0,
                      child: Center(
                        child: Container(
                          width:  80,
                          height: 80,
                          decoration: BoxDecoration(
                            color:  AppColors.orange,
                            shape:  BoxShape.circle,
                            border: Border.all(
                              color: AppColors.backgroundCard,
                              width: 4,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              initials,
                              style: const TextStyle(
                                fontSize:   28,
                                fontWeight: FontWeight.w900,
                                color:      Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 52),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.screenPadding,
                  ),
                  child: Column(
                    children: [

                      // Name
                      Text(
                        fullName,
                        style: const TextStyle(
                          fontSize:   AppSizes.fontXxl,
                          fontWeight: FontWeight.w900,
                          color:      AppColors.green,
                        ),
                      ),

                      const SizedBox(height: AppSizes.xs),

                      // Role + verified pills
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.md,
                              vertical:   AppSizes.xs,
                            ),
                            decoration: BoxDecoration(
                              color: role == 'hustler'
                                  ? AppColors.orangeLight
                                  : AppColors.greenLight,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusFull,
                              ),
                            ),
                            child: Text(
                              role == 'hustler' ? 'Hustler' : 'Buyer',
                              style: TextStyle(
                                fontSize:   AppSizes.fontSm,
                                fontWeight: FontWeight.w700,
                                color: role == 'hustler'
                                    ? AppColors.orange
                                    : AppColors.green,
                              ),
                            ),
                          ),
                          if (verified) ...[
                            const SizedBox(width: AppSizes.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.md,
                                vertical:   AppSizes.xs,
                              ),
                              decoration: BoxDecoration(
                                color:        AppColors.successBg,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusFull,
                                ),
                              ),
                              child: const Text(
                                '✓ Verified',
                                style: TextStyle(
                                  fontSize:   AppSizes.fontSm,
                                  fontWeight: FontWeight.w700,
                                  color:      AppColors.success,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: AppSizes.sm),

                      if (university.isNotEmpty)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size:  12,
                              color: AppColors.green,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              university,
                              style: const TextStyle(
                                fontSize:   AppSizes.fontSm,
                                color:      AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                      const SizedBox(height: AppSizes.lg),

                      // Stats card
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.lg,
                        ),
                        decoration: BoxDecoration(
                          color:        AppColors.backgroundCard,
                          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                          border: Border.all(color: AppColors.border, width: .5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _StatItem(value: '$services',  label: 'Services'),
                            _Divider(),
                            _StatItem(value: '$completed', label: 'Completed'),
                            _Divider(),
                            _StatItem(value: '$reviews',   label: 'Reviews'),
                            if (role == 'hustler') ...[
                              _Divider(),
                              _StatItem(
                                value: 'GH₵${earned.toStringAsFixed(0)}',
                                label: 'Earned',
                              ),
                            ],
                          ],
                        ),
                      ),

                      if (rating > 0) ...[
                        const SizedBox(height: AppSizes.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSizes.md,
                          ),
                          decoration: BoxDecoration(
                            color:        AppColors.backgroundCard,
                            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                            border: Border.all(color: AppColors.border, width: .5),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ...List.generate(
                                5,
                                (_) => const Icon(
                                  Icons.star_rounded,
                                  color: AppColors.orange,
                                  size:  18,
                                ),
                              ),
                              const SizedBox(width: AppSizes.sm),
                              Text(
                                '$rating ($reviews review'
                                '${reviews != 1 ? 's' : ''})',
                                style: const TextStyle(
                                  fontSize:   AppSizes.fontBase,
                                  fontWeight: FontWeight.w700,
                                  color:      AppColors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: AppSizes.md),

                      // My Orders
                      _MyOrdersSection(uid: uid),

                      const SizedBox(height: AppSizes.md),

                      // Contact info card
                      Container(
                        width:   double.infinity,
                        padding: const EdgeInsets.all(AppSizes.lg),
                        decoration: BoxDecoration(
                          color:        AppColors.backgroundCard,
                          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                          border: Border.all(color: AppColors.border, width: .5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Contact Info',
                              style: TextStyle(
                                fontSize:   AppSizes.fontLg,
                                fontWeight: FontWeight.w900,
                                color:      AppColors.green,
                              ),
                            ),
                            const SizedBox(height: AppSizes.md),
                            if (email.isNotEmpty)
                              _ContactRow(
                                icon:  Icons.mail_outline_rounded,
                                value: email,
                              ),
                            const SizedBox(height: AppSizes.sm),
                            _ContactRow(
                              icon:  Icons.phone_outlined,
                              value: phone.isNotEmpty ? phone : 'No phone added',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSizes.lg),

                      // Edit profile button
                      SizedBox(
                        width:  double.infinity,
                        child:  ElevatedButton.icon(
                          onPressed: () => context.push(AppRoutes.editProfile),
                          icon:  const Icon(Icons.edit_outlined, size: AppSizes.iconSm),
                          label: const Text('Edit Profile'),
                        ),
                      ),

                      const SizedBox(height: AppSizes.sm),

                      // Sign out button
                      OutlinedButton.icon(
                        onPressed: () async {
                          await AuthService().signOut();
                          if (context.mounted) {
                            context.go(AppRoutes.splash);
                          }
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: AppSizes.iconSm,
                        ),
                        label: const Text('Sign Out'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(
                            color: AppColors.error,
                            width: 1.5,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.xxxl),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Sub Widgets ───────────────────────────────────────────────────────────────

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize:   AppSizes.fontXxl,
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

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: .5, height: 36, color: AppColors.border);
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
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: AppSizes.fontBase,
              color:    AppColors.textBody,
            ),
          ),
        ),
      ],
    );
  }
}

// ── My Orders Section ─────────────────────────────────────────────────────────

class _MyOrdersSection extends StatelessWidget {
  const _MyOrdersSection({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<OrderModel>>(
      stream: FirestoreService().streamBuyerOrders(uid),
      builder: (context, snapshot) {
        final orders = snapshot.data ?? [];
        if (orders.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Orders',
              style: TextStyle(
                fontSize:   AppSizes.fontLg,
                fontWeight: FontWeight.w900,
                color:      AppColors.green,
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            ...orders.map((order) => _ProfileOrderCard(order: order, uid: uid)),
          ],
        );
      },
    );
  }
}

// ── Profile Order Card ────────────────────────────────────────────────────────

class _ProfileOrderCard extends StatefulWidget {
  const _ProfileOrderCard({required this.order, required this.uid});
  final OrderModel order;
  final String     uid;

  @override
  State<_ProfileOrderCard> createState() => _ProfileOrderCardState();
}

class _ProfileOrderCardState extends State<_ProfileOrderCard> {
  bool _hasReviewed    = false;
  bool _checkingReview = true;

  @override
  void initState() {
    super.initState();
    _checkReview();
  }

  Future<void> _checkReview() async {
    final has = await FirestoreService().hasReviewed(
      widget.order.id, widget.uid,
    );
    if (mounted) {
      setState(() { _hasReviewed = has; _checkingReview = false; });
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':   return AppColors.success;
      case 'in_progress': return AppColors.orange;
      case 'cancelled':   return AppColors.error;
      default:            return AppColors.info;
    }
  }

  String _statusLabel(String status) => status
      .replaceAll('_', ' ')
      .split(' ')
      .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : w)
      .join(' ');

  void _showReviewSheet(BuildContext context) {
    final order      = widget.order;
    double rating    = 5;
    final ctrlComment = TextEditingController();
    bool sending     = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Future<void> submit() async {
            setSheet(() => sending = true);
            await FirestoreService().addReview(ReviewModel(
              id:           '',
              serviceId:    order.serviceId,
              orderId:      order.id,
              reviewerId:   widget.uid,
              reviewerName: order.buyerName,
              rating:       rating.toInt(),
              comment:      ctrlComment.text.trim(),
            ));
            if (context.mounted) {
              Navigator.pop(context);
              setState(() => _hasReviewed = true);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content:         Text('Thank you for your review!'),
                backgroundColor: AppColors.success,
              ));
            }
          }

          return Container(
            padding: EdgeInsets.fromLTRB(
              AppSizes.screenPadding,
              AppSizes.lg,
              AppSizes.screenPadding,
              MediaQuery.of(ctx).viewInsets.bottom + AppSizes.xl,
            ),
            decoration: const BoxDecoration(
              color:        AppColors.backgroundCard,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppSizes.xl),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    margin: const EdgeInsets.only(bottom: AppSizes.lg),
                    decoration: BoxDecoration(
                      color:        AppColors.border,
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    ),
                  ),
                ),
                const Text(
                  'Rate Your Experience',
                  style: TextStyle(
                    fontSize:   AppSizes.fontLg,
                    fontWeight: FontWeight.w900,
                    color:      AppColors.green,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  order.serviceName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: AppSizes.fontSm,
                    color:    AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                RatingBar.builder(
                  initialRating: 5,
                  minRating:     1,
                  itemCount:     5,
                  itemPadding:   const EdgeInsets.symmetric(horizontal: 4),
                  itemBuilder: (_, __) =>
                      const Icon(Icons.star_rounded, color: AppColors.orange),
                  onRatingUpdate: (r) => setSheet(() => rating = r),
                ),
                const SizedBox(height: AppSizes.lg),
                TextField(
                  controller: ctrlComment,
                  maxLines:   3,
                  decoration: const InputDecoration(
                    hintText:           'Share your experience (optional)…',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSizes.xl),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: sending ? null : submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                    ),
                    child: sending
                        ? const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Submit Review',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color:      Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order       = widget.order;
    final statusColor = _statusColor(order.status);
    final statusLabel = _statusLabel(order.status);

    return Container(
      margin:  const EdgeInsets.only(bottom: AppSizes.sm),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border, width: .5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Title + status badge
          Row(
            children: [
              Expanded(
                child: Text(
                  order.serviceName,
                  style: const TextStyle(
                    fontSize:   AppSizes.fontBase,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.green,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.sm, vertical: 2,
                ),
                decoration: BoxDecoration(
                  color:        statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize:   AppSizes.fontXs,
                    fontWeight: FontWeight.w700,
                    color:      statusColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 3),
          Text(
            'by ${order.sellerName} · ${order.formattedTotal}',
            style: const TextStyle(
              fontSize: AppSizes.fontSm,
              color:    AppColors.textMuted,
            ),
          ),

          const SizedBox(height: AppSizes.sm),

          // Action buttons row
          Row(
            children: [

              // Track button — always visible
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push('/track-order/${order.id}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.green,
                    side: const BorderSide(color: AppColors.green, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Track',
                    style: TextStyle(fontSize: AppSizes.fontSm),
                  ),
                ),
              ),

              // Rate / Reviewed — only for completed orders
              if (order.isCompleted && !_checkingReview) ...[
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: _hasReviewed
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSizes.xs,
                          ),
                          decoration: BoxDecoration(
                            color:        AppColors.orangeLight,
                            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.star_rounded,
                                  color: AppColors.orange, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Reviewed',
                                style: TextStyle(
                                  fontSize:   AppSizes.fontSm,
                                  fontWeight: FontWeight.w700,
                                  color:      AppColors.orange,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ElevatedButton(
                          onPressed: () => _showReviewSheet(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.orange,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.xs,
                            ),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Rate',
                            style: TextStyle(
                              fontSize:   AppSizes.fontSm,
                              fontWeight: FontWeight.w700,
                              color:      Colors.white,
                            ),
                          ),
                        ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
