import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../navigation/app_router.dart';
import '../../../services/firestore_service.dart';
import '../../../models/service_model.dart';
import '../../../models/review_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/services_provider.dart';

class ServiceDetailScreen extends ConsumerStatefulWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});
  final String serviceId;

  @override
  ConsumerState<ServiceDetailScreen> createState() =>
      _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _animController;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;
  bool _isBookmarked = false;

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

  List<Color> _gradientColors(String category) {
    switch (category) {
      case 'Design & Creative':
        return [AppColors.orange, AppColors.orangeMid];
      case 'Tutoring':
        return [AppColors.green, AppColors.greenMid];
      case 'Tech & Dev':
        return [const Color(0xFF2d6bc4), const Color(0xFF5ea3f5)];
      case 'Food & Baking':
        return [const Color(0xFFe17055), const Color(0xFFfab1a0)];
      case 'Events & Music':
        return [const Color(0xFF00b894), const Color(0xFF55efc4)];
      default:
        return [AppColors.orange, AppColors.orangeMid];
    }
  }

  String _categoryEmoji(String category) {
    switch (category) {
      case 'Design & Creative': return '🎨';
      case 'Tutoring':          return '📖';
      case 'Tech & Dev':        return '💻';
      case 'Food & Baking':     return '🍱';
      case 'Events & Music':    return '🎵';
      default:                  return '🛒';
    }
  }

  @override
  Widget build(BuildContext context) {
    final serviceAsync   = ref.watch(singleServiceProvider(widget.serviceId));
    final reviewsAsync   = ref.watch(_reviewsProvider(widget.serviceId));
    final currentUid     = FirebaseAuth.instance.currentUser?.uid ?? '';
    final userAsync      = ref.watch(currentUserProvider);
    final reviewerName   = (userAsync.value?['fullName']  as String?)
                        ?? (userAsync.value?['firstName'] as String?)
                        ?? 'User';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: serviceAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.orange),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (service) {
          if (service == null) {
            return const Center(child: Text('Service not found'));
          }
          final gradient = _gradientColors(service.category);
          final emoji    = _categoryEmoji(service.category);

          return Stack(
            children: [

              // ── Scrollable Content ────────────────────────────────────
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Hero ─────────────────────────────────────────────
                    Stack(
                      children: [
                        Container(
                          height: 260,
                          width:  double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: gradient,
                              begin:  Alignment.topLeft,
                              end:    Alignment.bottomRight,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 80),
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
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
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
                                GestureDetector(
                                  onTap: () => setState(
                                    () => _isBookmarked = !_isBookmarked,
                                  ),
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
                                    child: Icon(
                                      _isBookmarked
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      color: Colors.white,
                                      size:  AppSizes.iconMd,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    // ── Body ─────────────────────────────────────────────
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: SlideTransition(
                        position: _slideAnim,
                        child: Padding(
                          padding: const EdgeInsets.all(
                            AppSizes.screenPadding,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              // Category badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.md,
                                  vertical:   AppSizes.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.orangeLight,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radiusFull,
                                  ),
                                ),
                                child: Text(
                                  service.category,
                                  style: const TextStyle(
                                    fontSize:   AppSizes.fontSm,
                                    fontWeight: FontWeight.w700,
                                    color:      AppColors.orange,
                                  ),
                                ),
                              ),

                              const SizedBox(height: AppSizes.sm),

                              // Title
                              Text(
                                service.title,
                                style: const TextStyle(
                                  fontSize:   28,
                                  fontWeight: FontWeight.w900,
                                  color:      AppColors.green,
                                ),
                              ),

                              const SizedBox(height: AppSizes.xs),

                              // Price
                              Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    service.formattedPrice,
                                    style: const TextStyle(
                                      fontSize:   28,
                                      fontWeight: FontWeight.w900,
                                      color:      AppColors.orange,
                                    ),
                                  ),
                                  if (service.expressPrice != null) ...[
                                    const SizedBox(width: AppSizes.md),
                                    Text(
                                      'Express: ${service.formattedExpressPrice}',
                                      style: const TextStyle(
                                        fontSize: AppSizes.fontSm,
                                        color:    AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),

                              const SizedBox(height: AppSizes.lg),

                              // Seller card
                              _SellerCard(
                                service: service,
                                onViewProfile: () => context.push(
                                  '/profile/${service.sellerId}',
                                ),
                              ),

                              const SizedBox(height: AppSizes.lg),

                              // About
                              const _SectionTitle(
                                title: 'About This Service',
                              ),
                              const SizedBox(height: AppSizes.sm),
                              Text(
                                service.description,
                                style: const TextStyle(
                                  fontSize: AppSizes.fontBase,
                                  color:    AppColors.textBody,
                                  height:   1.6,
                                ),
                              ),

                              const SizedBox(height: AppSizes.lg),

                              // What to expect
                              _WhatToExpect(service: service),

                              const SizedBox(height: AppSizes.lg),

                              // Reviews from Firestore
                              reviewsAsync.when(
                                loading: () => const SizedBox.shrink(),
                                error:   (e, _) => const SizedBox.shrink(),
                                data: (reviews) => _ReviewsSection(
                                  serviceId:    widget.serviceId,
                                  sellerId:     service.sellerId,
                                  currentUid:   currentUid,
                                  reviewerName: reviewerName,
                                  reviews:      reviews,
                                ),
                              ),

                              const SizedBox(height: 100),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Fixed Bottom Buttons ──────────────────────────────────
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
                        child: OutlinedButton.icon(
                          onPressed: () {
                            final buyerUid =
                                FirebaseAuth.instance.currentUser?.uid ?? '';
                            final convId =
                                '${buyerUid}_${service.sellerId}';
                            context.push(
                              '/inbox/$convId',
                              extra: {
                                'sellerId':   service.sellerId,
                                'sellerName': service.sellerName,
                              },
                            );
                          },
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: AppSizes.iconSm,
                          ),
                          label: const Text(
                            'Message',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => context.push(
                            AppRoutes.payment,
                            extra: {
                              'id':       service.id,
                              'title':    service.title,
                              'seller':   service.sellerName,
                              'sellerId': service.sellerId,
                              'price':    service.formattedPrice,
                              'rawPrice': service.price,
                              'emoji':    emoji,
                            },
                          ),
                          child: const Text('Book Now'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Reviews Provider ──────────────────────────────────────────────────────────

final _reviewsProvider =
    StreamProvider.family<List<ReviewModel>, String>((ref, serviceId) {
  return FirestoreService().streamReviews(serviceId);
});

// ── Seller Card ───────────────────────────────────────────────────────────────

class _SellerCard extends StatelessWidget {
  const _SellerCard({
    required this.service,
    required this.onViewProfile,
  });

  final ServiceModel service;
  final VoidCallback onViewProfile;

  String get _initials {
    final parts = service.sellerName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return service.sellerName.isNotEmpty
        ? service.sellerName[0].toUpperCase()
        : 'S';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border, width: .5),
      ),
      child: Row(
        children: [
          Container(
            width:  44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _initials,
                style: const TextStyle(
                  fontSize:   16,
                  fontWeight: FontWeight.w900,
                  color:      Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.sellerName,
                  style: const TextStyle(
                    fontSize:   AppSizes.fontBase,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.green,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size:  13,
                      color: AppColors.orange,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${service.rating} '
                      '(${service.reviews} review'
                      '${service.reviews != 1 ? 's' : ''})',
                      style: const TextStyle(
                        fontSize: AppSizes.fontSm,
                        color:    AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onViewProfile,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.md,
                vertical:   AppSizes.xs + 2,
              ),
              decoration: BoxDecoration(
                color:        AppColors.orangeLight,
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              ),
              child: const Text(
                'View Profile',
                style: TextStyle(
                  fontSize:   AppSizes.fontSm,
                  fontWeight: FontWeight.w700,
                  color:      AppColors.orange,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── What To Expect ────────────────────────────────────────────────────────────

class _WhatToExpect extends StatelessWidget {
  const _WhatToExpect({required this.service});
  final ServiceModel service;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border, width: .5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'What to Expect'),
          const SizedBox(height: AppSizes.md),
          _ExpectRow(
            label: 'Default Price',
            value: '${service.formattedPrice} · '
                'Delivery: ${service.deliveryStandard}',
          ),
          if (service.expressPrice != null) ...[
            const SizedBox(height: AppSizes.sm),
            _ExpectRow(
              label: 'Express Option',
              value: '${service.formattedExpressPrice} · '
                  'Delivery: ${service.deliveryExpress ?? "TBD"}',
            ),
          ],
          if (service.portfolio != null) ...[
            const SizedBox(height: AppSizes.sm),
            _ExpectRow(
              label:  'Portfolio',
              value:  service.portfolio!,
              isLink: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _ExpectRow extends StatelessWidget {
  const _ExpectRow({
    required this.label,
    required this.value,
    this.isLink = false,
  });

  final String label;
  final String value;
  final bool   isLink;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize:   AppSizes.fontSm,
            fontWeight: FontWeight.w800,
            color:      AppColors.green,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize:   AppSizes.fontSm,
            color: isLink ? AppColors.orange : AppColors.textBody,
            decoration: isLink
                ? TextDecoration.underline
                : TextDecoration.none,
            decorationColor: AppColors.orange,
          ),
        ),
      ],
    );
  }
}

// ── Reviews Section ───────────────────────────────────────────────────────────

class _ReviewsSection extends StatefulWidget {
  const _ReviewsSection({
    required this.serviceId,
    required this.sellerId,
    required this.currentUid,
    required this.reviewerName,
    required this.reviews,
  });

  final String           serviceId;
  final String           sellerId;
  final String           currentUid;
  final String           reviewerName;
  final List<ReviewModel> reviews;

  @override
  State<_ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<_ReviewsSection> {

  void _showReviewSheet(BuildContext context) {
    double rating      = 0;
    final  ctrlComment = TextEditingController();
    bool   sending     = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {

          Future<void> submit() async {
            if (rating == 0) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content:         Text('Please select a star rating'),
                backgroundColor: AppColors.error,
              ));
              return;
            }
            if (ctrlComment.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content:         Text('Please write a comment'),
                backgroundColor: AppColors.error,
              ));
              return;
            }
            setSheet(() => sending = true);
            try {
              await FirestoreService().addReview(ReviewModel(
                id:           '',
                serviceId:    widget.serviceId,
                orderId:      '',
                reviewerId:   widget.currentUid,
                reviewerName: widget.reviewerName,
                rating:       rating.toInt(),
                comment:      ctrlComment.text.trim(),
              ));
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content:         Text('Thank you for your review!'),
                  backgroundColor: AppColors.success,
                ));
              }
            } catch (e) {
              setSheet(() => sending = false);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content:         Text('Failed to submit: $e'),
                  backgroundColor: AppColors.error,
                ));
              }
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
                // drag handle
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
                  'Rate this Service',
                  style: TextStyle(
                    fontSize:   AppSizes.fontLg,
                    fontWeight: FontWeight.w900,
                    color:      AppColors.green,
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                RatingBar.builder(
                  initialRating:   0,
                  minRating:       1,
                  itemCount:       5,
                  allowHalfRating: false,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 6),
                  itemBuilder: (_, __) =>
                      const Icon(Icons.star_rounded, color: AppColors.orange),
                  unratedColor: AppColors.border,
                  onRatingUpdate: (r) => setSheet(() => rating = r),
                ),
                const SizedBox(height: AppSizes.lg),
                TextField(
                  controller: ctrlComment,
                  maxLines:   4,
                  decoration: const InputDecoration(
                    hintText:           'Write your review here…',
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
    final reviews = widget.reviews;

    // Compute average from the live streamed list — never uses stale service.rating
    final avg = reviews.isEmpty
        ? 0.0
        : reviews.fold<double>(0, (sum, r) => sum + r.rating) /
            reviews.length;

    final canReview = widget.currentUid.isNotEmpty &&
        widget.currentUid != widget.sellerId;

    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border, width: .5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const _SectionTitle(title: 'Reviews'),
          const SizedBox(height: AppSizes.md),

          // Average rating row
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.orange, size: 32),
              const SizedBox(width: AppSizes.sm),
              Text(
                avg.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize:   32,
                  fontWeight: FontWeight.w900,
                  color:      AppColors.green,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Text(
                'Based on ${reviews.length} '
                'review${reviews.length != 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: AppSizes.fontSm,
                  color:    AppColors.textMuted,
                ),
              ),
            ],
          ),

          // Individual review tiles
          if (reviews.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            const Divider(color: AppColors.borderLight, thickness: .5),
            const SizedBox(height: AppSizes.md),
            ...reviews.map((review) => _ReviewTile(review: review)),
          ],

          // Write a Review button — visible to every authenticated non-seller
          if (canReview) ...[
            const SizedBox(height: AppSizes.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showReviewSheet(context),
                icon:  const Icon(
                  Icons.star_outline_rounded,
                  size: AppSizes.iconSm,
                ),
                label: const Text('Write a Review'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.orange,
                  side: const BorderSide(
                    color: AppColors.orange,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final ReviewModel review;

  String get _initials {
    final parts = review.reviewerName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return review.reviewerName.isNotEmpty
        ? review.reviewerName[0].toUpperCase()
        : 'U';
  }

  String get _formattedDate {
    if (review.createdAt == null) return '';
    final d = review.createdAt!;
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width:  36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _initials,
                style: const TextStyle(
                  fontSize:   12,
                  fontWeight: FontWeight.w800,
                  color:      Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      review.reviewerName,
                      style: const TextStyle(
                        fontSize:   AppSizes.fontBase,
                        fontWeight: FontWeight.w800,
                        color:      AppColors.green,
                      ),
                    ),
                    Text(
                      _formattedDate,
                      style: const TextStyle(
                        fontSize: AppSizes.fontXs,
                        color:    AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: List.generate(
                    review.rating,
                    (_) => const Icon(
                      Icons.star_rounded,
                      color: AppColors.orange,
                      size:  14,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  review.comment,
                  style: const TextStyle(
                    fontSize: AppSizes.fontSm,
                    color:    AppColors.textBody,
                    height:   1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section Title ─────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize:   AppSizes.fontLg,
        fontWeight: FontWeight.w900,
        color:      AppColors.green,
      ),
    );
  }
}