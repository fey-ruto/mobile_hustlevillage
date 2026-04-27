import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../models/order_model.dart';
import '../../../models/review_model.dart';
import '../../../services/firestore_service.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<List<OrderModel>>(
        stream: FirestoreService().streamBuyerOrders(
          FirebaseAuth.instance.currentUser?.uid ?? '',
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            );
          }

          final orders = snapshot.data ?? [];
          final order  = orders.cast<OrderModel?>().firstWhere(
            (o) => o?.id == orderId,
            orElse: () => null,
          );

          if (order == null) {
            return _NotFound(onBack: () => context.pop());
          }

          return _TrackingBody(order: order);
        },
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _Header(title: 'Track Order', onBack: onBack),
          const Expanded(
            child: Center(
              child: Text(
                'Order not found.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackingBody extends StatefulWidget {
  const _TrackingBody({required this.order});
  final OrderModel order;

  @override
  State<_TrackingBody> createState() => _TrackingBodyState();
}

class _TrackingBodyState extends State<_TrackingBody> {
  bool _hasReviewed = false;
  bool _checkingReview = true;

  @override
  void initState() {
    super.initState();
    _checkReview();
  }

  Future<void> _checkReview() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final has = await FirestoreService().hasReviewed(widget.order.id, uid);
    if (mounted) setState(() { _hasReviewed = has; _checkingReview = false; });
  }

  List<_Step> _steps(OrderModel o) => [
        const _Step(
          label: 'Order Placed',
          desc:  'Your order has been received.',
          done:  true,
        ),
        _Step(
          label: 'Hustler Accepted',
          desc:  'The hustler has started working on your order.',
          done:  o.isInProgress || o.isCompleted,
        ),
        _Step(
          label: 'Work Delivered',
          desc:  'The hustler has completed the work.',
          done:  o.isCompleted,
        ),
        _Step(
          label: 'Payment Released',
          desc:  'Payment has been released to the hustler.',
          done:  o.isCompleted,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final steps = _steps(order);
    return SafeArea(
      child: Column(
        children: [
          _Header(title: 'Track Order', onBack: () => context.pop()),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Order summary card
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
                        Text(
                          order.serviceName,
                          style: const TextStyle(
                            fontSize:   AppSizes.fontLg,
                            fontWeight: FontWeight.w800,
                            color:      AppColors.textBody,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'by ${order.sellerName} · ${order.package}',
                          style: const TextStyle(
                            fontSize: AppSizes.fontSm,
                            color:    AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: AppSizes.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _InfoChip(
                              label: order.formattedTotal,
                              color: AppColors.orange,
                            ),
                            _StatusChip(status: order.status),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSizes.xl),

                  const Text(
                    'Order Progress',
                    style: TextStyle(
                      fontSize:   AppSizes.fontLg,
                      fontWeight: FontWeight.w800,
                      color:      AppColors.green,
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),

                  ...List.generate(steps.length, (i) => _TimelineItem(
                    step:   steps[i],
                    isLast: i == steps.length - 1,
                  )),

                  const SizedBox(height: AppSizes.xl),

                  // Message hustler
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
                        context.push(
                          '/inbox/${uid}_${order.sellerId}',
                          extra: {
                            'sellerId':   order.sellerId,
                            'sellerName': order.sellerName,
                          },
                        );
                      },
                      icon:  const Icon(Icons.chat_bubble_outline_rounded,
                          size: AppSizes.iconSm),
                      label: Text('Message ${order.sellerName}'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.green,
                        side: const BorderSide(color: AppColors.green, width: 1.5),
                      ),
                    ),
                  ),

                  // Review area — only when completed
                  if (order.isCompleted && !_checkingReview) ...[
                    const SizedBox(height: AppSizes.md),
                    if (_hasReviewed)
                      Container(
                        width:   double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.md,
                        ),
                        decoration: BoxDecoration(
                          color:        AppColors.orangeLight,
                          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.star_rounded, color: AppColors.orange, size: 18),
                            SizedBox(width: AppSizes.xs),
                            Text(
                              'You reviewed this order',
                              style: TextStyle(
                                fontSize:   AppSizes.fontBase,
                                fontWeight: FontWeight.w700,
                                color:      AppColors.orange,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _showReviewSheet(context, order),
                          icon:  const Icon(Icons.star_outline_rounded,
                              size: AppSizes.iconSm, color: Colors.white),
                          label: const Text(
                            'Leave a Review',
                            style: TextStyle(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.orange,
                          ),
                        ),
                      ),
                  ],

                  const SizedBox(height: AppSizes.xxxl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showReviewSheet(BuildContext context, OrderModel order) {
    double rating      = 5;
    final  ctrlComment = TextEditingController();
    bool   sending     = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Future<void> submit() async {
            setSheet(() => sending = true);
            final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
            await FirestoreService().addReview(ReviewModel(
              id:           '',
              serviceId:    order.serviceId,
              orderId:      order.id,
              reviewerId:   uid,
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
                  style: const TextStyle(
                    fontSize: AppSizes.fontSm,
                    color:    AppColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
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
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onBack});
  final String       title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color:   AppColors.green,
      padding: EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        MediaQuery.of(context).padding.top + AppSizes.sm,
        AppSizes.screenPadding,
        AppSizes.md,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white70, size: AppSizes.iconMd),
          ),
          const SizedBox(width: AppSizes.md),
          Text(
            title,
            style: const TextStyle(
              fontSize:   AppSizes.fontLg,
              fontWeight: FontWeight.w800,
              color:      Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _Step {
  const _Step({
    required this.label,
    required this.desc,
    required this.done,
  });
  final String label;
  final String desc;
  final bool   done;
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.step, required this.isLast});
  final _Step step;
  final bool  isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width:  24,
              height: 24,
              decoration: BoxDecoration(
                color: step.done ? AppColors.green : AppColors.border,
                shape: BoxShape.circle,
              ),
              child: step.done
                  ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: step.done ? AppColors.green : AppColors.border,
              ),
          ],
        ),
        const SizedBox(width: AppSizes.md),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.label,
                  style: TextStyle(
                    fontSize:   AppSizes.fontBase,
                    fontWeight: FontWeight.w700,
                    color: step.done ? AppColors.green : AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  step.desc,
                  style: const TextStyle(
                    fontSize: AppSizes.fontXs,
                    color:    AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.color});
  final String label;
  final Color  color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical:   AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color:        color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize:   AppSizes.fontSm,
          fontWeight: FontWeight.w800,
          color:      color,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final String status;

  Color get _color {
    switch (status) {
      case 'completed':   return AppColors.success;
      case 'in_progress': return AppColors.orange;
      case 'cancelled':   return AppColors.error;
      default:            return AppColors.info;
    }
  }

  String get _label =>
      status.replaceAll('_', ' ').split(' ').map((w) =>
        w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : w,
      ).join(' ');

  @override
  Widget build(BuildContext context) {
    return _InfoChip(label: _label, color: _color);
  }
}
