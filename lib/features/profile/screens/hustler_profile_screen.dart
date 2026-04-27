import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../navigation/app_router.dart';
import '../../../services/firestore_service.dart';
import '../../../models/user_model.dart';
import '../../../models/service_model.dart';
import '../../home/widgets/service_card.dart' show ServiceCard;

class HustlerProfileScreen extends ConsumerStatefulWidget {
  const HustlerProfileScreen({super.key, required this.hustlerId});
  final String hustlerId;

  @override
  ConsumerState<HustlerProfileScreen> createState() =>
      _HustlerProfileScreenState();
}

class _HustlerProfileScreenState
    extends ConsumerState<HustlerProfileScreen>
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<UserModel?>(
        stream: FirestoreService().streamUser(widget.hustlerId),
        builder: (context, userSnap) {
          if (userSnap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            );
          }

          // Use Firestore data if available otherwise use placeholder
          final user = userSnap.data;
          final name = user?.fullName ?? 'Hustler';
          final initials = user?.initials ?? 'H';
          final university = user?.university ?? 'Ashesi University';
          final rating  = user?.rating  ?? 0.0;
          final reviews = user?.reviews ?? 0;
          final services = user?.services ?? 0;
          final completed = user?.completed ?? 0;

          return Stack(
            children: [

              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [

                    // ── Banner ──────────────────────────────────────────
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          height: 140,
                          width:  double.infinity,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.orange, AppColors.orangeMid],
                              begin:  Alignment.topLeft,
                              end:    Alignment.bottomRight,
                            ),
                          ),
                        ),
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              AppSizes.screenPadding,
                            ),
                            child: GestureDetector(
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
                                color:  AppColors.green,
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

                    // ── Profile Info ────────────────────────────────────
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: SlideTransition(
                        position: _slideAnim,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.screenPadding,
                          ),
                          child: Column(
                            children: [

                              // Name
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize:   AppSizes.fontXxl,
                                  fontWeight: FontWeight.w900,
                                  color:      AppColors.green,
                                ),
                              ),

                              const SizedBox(height: 4),

                              // Member since
                              if (user?.createdAt != null)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size:  11,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Member since '
                                      '${_formatDate(user!.createdAt!)}',
                                      style: const TextStyle(
                                        fontSize: AppSizes.fontSm,
                                        color:    AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),

                              const SizedBox(height: AppSizes.md),

                              // University pill
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.md,
                                  vertical:   AppSizes.xs,
                                ),
                                decoration: BoxDecoration(
                                  color:        AppColors.greenLight,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radiusFull,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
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
                                        fontWeight: FontWeight.w700,
                                        color:      AppColors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: AppSizes.lg),

                              // Stats card
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSizes.lg,
                                ),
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
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _StatItem(
                                      value: '$services',
                                      label: 'Services',
                                    ),
                                    _VerticalDivider(),
                                    _StatItem(
                                      value: '$completed',
                                      label: 'Completed',
                                    ),
                                    _VerticalDivider(),
                                    _StatItem(
                                      value: '$reviews',
                                      label: 'Reviews',
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: AppSizes.sm),

                              // Rating row
                              if (rating > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSizes.md,
                                  ),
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
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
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

                              const SizedBox(height: AppSizes.lg),

                              // Services by this hustler
                              StreamBuilder<List<ServiceModel>>(
                                stream: FirestoreService()
                                    .streamSellerServices(widget.hustlerId),
                                builder: (context, servSnap) {
                                  final sellerServices =
                                      servSnap.data ?? [];
                                  if (sellerServices.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return _ProfileSection(
                                    title: 'Services by $name',
                                    child: ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: sellerServices.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: AppSizes.md),
                                      itemBuilder: (context, i) {
                                        final s = sellerServices[i];
                                        final serviceMap = {
                                          'id':       s.id,
                                          'title':    s.title,
                                          'category': s.category,
                                          'price':    s.formattedPrice,
                                          'rawPrice': s.price,
                                          'seller':   s.sellerName,
                                          'verified': true,
                                          'rating':   s.rating,
                                          'reviews':  s.reviews,
                                          'gradient': [
                                            AppColors.orange,
                                            AppColors.orangeMid,
                                          ],
                                          'emoji': '🎨',
                                        };
                                        return ServiceCard(
                                          service:   serviceMap,
                                          onTap: () => context.push(
                                            '/services/${s.id}',
                                          ),
                                          onBookTap: () => context.push(
                                            AppRoutes.payment,
                                            extra: serviceMap,
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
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

              // ── Fixed Bottom Button ─────────────────────────────────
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
                  child: ElevatedButton.icon(
                    onPressed: () => context.push(
                      '/inbox/${widget.hustlerId}',
                    ),
                    icon: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: AppSizes.iconSm,
                    ),
                    label: const Text('Message Hustler'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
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

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: .5, height: 36, color: AppColors.border);
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            title,
            style: const TextStyle(
              fontSize:   AppSizes.fontLg,
              fontWeight: FontWeight.w900,
              color:      AppColors.green,
            ),
          ),
          const SizedBox(height: AppSizes.md),
          child,
        ],
      ),
    );
  }
}