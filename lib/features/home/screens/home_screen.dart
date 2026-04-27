import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../navigation/app_router.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../services/providers/services_provider.dart';
import '../widgets/service_card.dart' show ServiceCard;
import '../widgets/category_chip.dart' show CategoryChip;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {

  int    _selectedCategory = 0;
  int    _currentNavIndex  = 0;

  late AnimationController _animController;
  late Animation<Offset>   _headerSlide;
  late Animation<double>   _bodyFade;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 800),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end:   Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve:  Curves.easeOutCubic,
    ));
    _bodyFade = CurvedAnimation(
      parent: _animController,
      curve:  const Interval(0.3, 1.0, curve: Curves.easeIn),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    setState(() => _currentNavIndex = index);
    switch (index) {
      case 0:
        break;
      case 1:
        context.push(AppRoutes.services);
        break;
      case 2:
        context.push(AppRoutes.inbox);
        break;
      case 3:
        context.push(AppRoutes.myProfile);
        break;
    }
  }

  List<Map<String, dynamic>> _mapEmoji(String category) {
    const map = {
      'Design & Creative': {'emoji': '🎨', 'colors': [AppColors.orange, AppColors.orangeMid]},
      'Tutoring':          {'emoji': '📖', 'colors': [AppColors.green,  AppColors.greenMid]},
      'Tech & Dev':        {'emoji': '💻', 'colors': [Color(0xFF2d6bc4), Color(0xFF5ea3f5)]},
      'Food & Baking':     {'emoji': '🍱', 'colors': [Color(0xFFe17055), Color(0xFFfab1a0)]},
      'Events & Music':    {'emoji': '🎵', 'colors': [Color(0xFF00b894), Color(0xFF55efc4)]},
    };
    return [map[category] ?? {'emoji': '🛒', 'colors': [AppColors.orange, AppColors.orangeMid]}];
  }

  @override
  Widget build(BuildContext context) {
    final selectedCat   = AppStrings.categories[_selectedCategory];
    final servicesAsync = selectedCat == 'All'
        ? ref.watch(servicesStreamProvider)
        : ref.watch(servicesByCategoryProvider(selectedCat));
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [

          // ── Green Header ──────────────────────────────────────────────
          SlideTransition(
            position: _headerSlide,
            child: _HomeHeader(
              onSearchTap:       () => context.push(AppRoutes.services),
              onNotificationTap: () {},
            ),
          ),

          // ── Body ──────────────────────────────────────────────────────
          Expanded(
            child: FadeTransition(
              opacity: _bodyFade,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const SizedBox(height: AppSizes.lg),

                    // Category chips
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.screenPadding,
                        ),
                        itemCount: AppStrings.categories.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: AppSizes.sm),
                        itemBuilder: (context, i) => CategoryChip(
                          label:    AppStrings.categories[i],
                          selected: _selectedCategory == i,
                          onTap: () =>
                              setState(() => _selectedCategory = i),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSizes.lg),

                    // Section title
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.screenPadding,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            AppStrings.trending,
                            style: TextStyle(
                              fontSize:   AppSizes.fontLg,
                              fontWeight: FontWeight.w800,
                              color:      AppColors.green,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push(AppRoutes.services),
                            child: const Text(
                              'See all',
                              style: TextStyle(
                                fontSize:   AppSizes.fontSm,
                                fontWeight: FontWeight.w700,
                                color:      AppColors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSizes.md),

                    // ── Live Services from Firestore ──────────────────
                    servicesAsync.when(
                      loading: () => const _ServicesShimmer(),
                      error:   (e, _) => _ErrorState(message: e.toString()),
                      data:    (services) {
                        if (services.isEmpty) {
                          return const _EmptyState();
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          physics:    const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.screenPadding,
                          ),
                          itemCount: services.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: AppSizes.md),
                          itemBuilder: (context, i) {
                            final s       = services[i];
                            final emojiData = _mapEmoji(s.category)[0];
                            final serviceMap = {
                              'id':       s.id,
                              'title':    s.title,
                              'category': s.category,
                              'price':    s.formattedPrice,
                              'rawPrice': s.price,
                              'seller':   s.sellerName,
                              'sellerId': s.sellerId,
                              'verified': true,
                              'rating':   s.rating,
                              'reviews':  s.reviews,
                              'gradient': emojiData['colors'],
                              'emoji':    emojiData['emoji'],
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
                        );
                      },
                    ),

                    const SizedBox(height: AppSizes.xxxl),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Bottom Navigation ─────────────────────────────────────────────
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentNavIndex,
        onTap:        _onNavTap,
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader({
    required this.onSearchTap,
    required this.onNotificationTap,
  });

  final VoidCallback onSearchTap;
  final VoidCallback onNotificationTap;

  String _getInitials(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'HV';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final userData  = userAsync.value;
    final firstName = userData?['firstName'] as String? ?? 'there';
    final fullName  = userData?['fullName']  as String? ?? '';
    final initials  = fullName.isNotEmpty ? _getInitials(fullName) : (firstName.isNotEmpty ? firstName[0].toUpperCase() : 'HV');

    return Container(
      width:   double.infinity,
      color:   AppColors.green,
      padding: EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        MediaQuery.of(context).padding.top + AppSizes.md,
        AppSizes.screenPadding,
        AppSizes.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      AppStrings.goodMorning,
                      style: TextStyle(
                        fontSize: AppSizes.fontSm,
                        color:    Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Hi, $firstName!',
                      style: const TextStyle(
                        fontSize:   AppSizes.fontXl,
                        fontWeight: FontWeight.w900,
                        color:      Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onNotificationTap,
                child: Container(
                  width:  38,
                  height: 38,
                  margin: const EdgeInsets.only(right: AppSizes.sm),
                  decoration: BoxDecoration(
                    color:        Colors.white12,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size:  AppSizes.iconMd,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => context.push(AppRoutes.myProfile),
                child: Container(
                  width:  38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontSize:   11,
                        fontWeight: FontWeight.w800,
                        color:      Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          GestureDetector(
            onTap: onSearchTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.md,
                vertical:   AppSizes.md,
              ),
              decoration: BoxDecoration(
                color:        Colors.white12,
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                border: Border.all(color: Colors.white24, width: 1),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: Colors.white60,
                    size:  AppSizes.iconMd,
                  ),
                  SizedBox(width: AppSizes.sm),
                  Text(
                    AppStrings.searchHint,
                    style: TextStyle(
                      fontSize: AppSizes.fontBase,
                      color:    Colors.white60,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Loading Shimmer ───────────────────────────────────────────────────────────

class _ServicesShimmer extends StatelessWidget {
  const _ServicesShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.screenPadding,
      ),
      child: Column(
        children: List.generate(
          3,
          (_) => Container(
            height: 200,
            margin: const EdgeInsets.only(bottom: AppSizes.md),
            decoration: BoxDecoration(
              color:        AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              border: Border.all(color: AppColors.border, width: .5),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSizes.xxxl),
      child: Column(
        children: [
          Text('🔍', style: TextStyle(fontSize: 40)),
          SizedBox(height: AppSizes.md),
          Text(
            'No services in this category yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize:   AppSizes.fontBase,
              fontWeight: FontWeight.w700,
              color:      AppColors.green,
            ),
          ),
          SizedBox(height: AppSizes.xs),
          Text(
            'Check back soon or browse all categories',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppSizes.fontSm,
              color:    AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Error State ───────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.xxxl),
      child: Column(
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 40)),
          const SizedBox(height: AppSizes.md),
          const Text(
            'Something went wrong',
            style: TextStyle(
              fontSize:   AppSizes.fontBase,
              fontWeight: FontWeight.w700,
              color:      AppColors.green,
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: AppSizes.fontSm,
              color:    AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Nav ────────────────────────────────────────────────────────────────

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    {'icon': Icons.home_rounded,                'label': 'Home'},
    {'icon': Icons.search_rounded,              'label': 'Explore'},
    {'icon': Icons.chat_bubble_outline_rounded, 'label': 'Messages'},
    {'icon': Icons.person_outline_rounded,      'label': 'Profile'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border(
          top: BorderSide(color: AppColors.border, width: .5),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_items.length, (i) {
          final selected = currentIndex == i;
          return GestureDetector(
            onTap:    () => onTap(i),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.lg,
                vertical:   AppSizes.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _items[i]['icon'] as IconData,
                    size:  AppSizes.iconLg,
                    color: selected
                        ? AppColors.orange
                        : AppColors.textMuted,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _items[i]['label'] as String,
                    style: TextStyle(
                      fontSize:   AppSizes.fontXs,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? AppColors.orange
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}