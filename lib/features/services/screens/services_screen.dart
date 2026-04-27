import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../navigation/app_router.dart';
import '../providers/services_provider.dart';
import '../../home/widgets/category_chip.dart' show CategoryChip;
import '../../home/widgets/service_card.dart' show ServiceCard;

class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {

  final _searchController = TextEditingController();

  int    _selectedCategory = 0;
  String _sortBy           = 'Recommended';
  double _maxPrice         = 5000;
  int?   _minRating;
  String _searchQuery      = '';
  bool   _showFilters      = false;

  final List<String> _sortOptions = [
    'Recommended',
    'Most Popular',
    'Highest Rated',
    'Newest',
    'Price: Low to High',
    'Price: High to Low',
  ];

  List<Map<String, dynamic>> _buildServiceMaps(List<dynamic> services) {
    const emojiMap = {
      'Design & Creative': {'emoji': '🎨', 'colors': [AppColors.orange, AppColors.orangeMid]},
      'Tutoring':          {'emoji': '📖', 'colors': [AppColors.green,  AppColors.greenMid]},
      'Tech & Dev':        {'emoji': '💻', 'colors': [Color(0xFF2d6bc4), Color(0xFF5ea3f5)]},
      'Food & Baking':     {'emoji': '🍱', 'colors': [Color(0xFFe17055), Color(0xFFfab1a0)]},
      'Events & Music':    {'emoji': '🎵', 'colors': [Color(0xFF00b894), Color(0xFF55efc4)]},
    };

    return services.map((s) {
      final emojiData = emojiMap[s.category] ??
          {'emoji': '🛒', 'colors': [AppColors.orange, AppColors.orangeMid]};
      return {
        'id':         s.id,
        'title':      s.title,
        'category':   s.category,
        'price':      s.formattedPrice,
        'rawPrice':   s.price,
        'seller':     s.sellerName,
        'sellerId':   s.sellerId,
        'verified':   true,
        'rating':     s.rating,
        'reviews':    s.reviews,
        'gradient':   emojiData['colors'],
        'emoji':      emojiData['emoji'],
        'university': s.university,
      };
    }).toList();
  }

  List<Map<String, dynamic>> _applyFilters(List<Map<String, dynamic>> result) {
    if (_selectedCategory != 0) {
      final cat = AppStrings.categories[_selectedCategory];
      result = result.where((s) => s['category'] == cat).toList();
    }
    if (_searchQuery.isNotEmpty) {
      result = result.where((s) =>
        (s['title'] as String).toLowerCase().contains(_searchQuery.toLowerCase()) ||
        (s['seller'] as String).toLowerCase().contains(_searchQuery.toLowerCase()),
      ).toList();
    }
    result = result.where((s) {
      final raw = s['rawPrice'] as int;
      return raw == 0 || raw <= _maxPrice;
    }).toList();
    if (_minRating != null) {
      result = result
          .where((s) => (s['rating'] as double) >= _minRating!)
          .toList();
    }
    switch (_sortBy) {
      case 'Highest Rated':
        result.sort((a, b) =>
            (b['rating'] as double).compareTo(a['rating'] as double));
        break;
      case 'Price: Low to High':
        result.sort((a, b) =>
            (a['rawPrice'] as int).compareTo(b['rawPrice'] as int));
        break;
      case 'Price: High to Low':
        result.sort((a, b) =>
            (b['rawPrice'] as int).compareTo(a['rawPrice'] as int));
        break;
      case 'Most Popular':
        result.sort((a, b) =>
            (b['reviews'] as int).compareTo(a['reviews'] as int));
        break;
    }
    return result;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(servicesStreamProvider);
    final filtered = servicesAsync.whenData(
      (all) => _applyFilters(_buildServiceMaps(all)),
    ).value ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Top Bar ───────────────────────────────────────────────────
            Container(
              color:   AppColors.background,
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.md,
                AppSizes.screenPadding,
                AppSizes.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Header row
                  Row(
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
                      const Expanded(
                        child: Text(
                          AppStrings.servicesTitle,
                          style: TextStyle(
                            fontSize:   AppSizes.fontXl,
                            fontWeight: FontWeight.w900,
                            color:      AppColors.green,
                          ),
                        ),
                      ),

                      // Filter toggle button
                      GestureDetector(
                        onTap: () =>
                            setState(() => _showFilters = !_showFilters),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.md,
                            vertical:   AppSizes.sm,
                          ),
                          decoration: BoxDecoration(
                            color: _showFilters
                                ? AppColors.green
                                : AppColors.backgroundCard,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusMd,
                            ),
                            border: Border.all(
                              color: AppColors.green,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.tune_rounded,
                                size:  14,
                                color: _showFilters
                                    ? Colors.white
                                    : AppColors.green,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Filters',
                                style: TextStyle(
                                  fontSize:   AppSizes.fontSm,
                                  fontWeight: FontWeight.w700,
                                  color: _showFilters
                                      ? Colors.white
                                      : AppColors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSizes.md),

                  // Search bar
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: const TextStyle(
                      fontSize: AppSizes.fontBase,
                      color:    AppColors.textBody,
                    ),
                    decoration: InputDecoration(
                      hintText:    AppStrings.searchServices,
                      prefixIcon:  const Icon(
                        Icons.search_rounded,
                        color: AppColors.textMuted,
                        size:  AppSizes.iconMd,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              child: const Icon(
                                Icons.close_rounded,
                                color: AppColors.textMuted,
                                size:  AppSizes.iconMd,
                              ),
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(height: AppSizes.md),

                  // Category chips
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount:       AppStrings.categories.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: AppSizes.sm),
                      itemBuilder: (context, i) => CategoryChip(
                        label:    AppStrings.categories[i],
                        selected: _selectedCategory == i,
                        onTap:    () =>
                            setState(() => _selectedCategory = i),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Filter Panel ──────────────────────────────────────────────
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve:    Curves.easeOutCubic,
              child: _showFilters
                  ? _FilterPanel(
                      maxPrice:  _maxPrice,
                      minRating: _minRating,
                      sortBy:    _sortBy,
                      sortOptions: _sortOptions,
                      onMaxPriceChanged: (v) =>
                          setState(() => _maxPrice = v),
                      onRatingChanged: (v) =>
                          setState(() => _minRating = v),
                      onSortChanged: (v) =>
                          setState(() => _sortBy = v!),
                      onReset: () => setState(() {
                        _maxPrice  = 5000;
                        _minRating = null;
                        _sortBy    = 'Recommended';
                      }),
                    )
                  : const SizedBox.shrink(),
            ),

            // ── Sort + Count Row ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.screenPadding,
                vertical:   AppSizes.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${filtered.length} services found',
                    style: const TextStyle(
                      fontSize:   AppSizes.fontSm,
                      color:      AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showSortSheet(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.md,
                        vertical:   AppSizes.xs + 2,
                      ),
                      decoration: BoxDecoration(
                        color:        AppColors.backgroundCard,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(
                          color: AppColors.border,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            _sortBy,
                            style: const TextStyle(
                              fontSize:   AppSizes.fontSm,
                              fontWeight: FontWeight.w700,
                              color:      AppColors.green,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size:  16,
                            color: AppColors.green,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Services List ─────────────────────────────────────────────
            Expanded(
              child: servicesAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.orange),
                ),
                error: (e, _) => Center(
                  child: Text(
                    'Error loading services: $e',
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
                data: (_) {
                  if (filtered.isEmpty) return const _EmptyState();
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      AppSizes.xs,
                      AppSizes.screenPadding,
                      AppSizes.xxxl,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSizes.md),
                    itemBuilder: (context, i) {
                      final service = filtered[i];
                      return ServiceCard(
                        service:   service,
                        onTap: () => context.push(
                          '/services/${service['id']}',
                        ),
                        onBookTap: () => context.push(
                          AppRoutes.payment,
                          extra: service,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context:       context,
      backgroundColor: AppColors.backgroundCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.xl),
        ),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sort By',
              style: TextStyle(
                fontSize:   AppSizes.fontXl,
                fontWeight: FontWeight.w900,
                color:      AppColors.green,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            ..._sortOptions.map((option) => GestureDetector(
              onTap: () {
                setState(() => _sortBy = option);
                Navigator.pop(context);
              },
              child: Container(
                width:   double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSizes.md,
                ),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.borderLight,
                      width: .5,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      option,
                      style: TextStyle(
                        fontSize:   AppSizes.fontBase,
                        fontWeight: FontWeight.w600,
                        color: _sortBy == option
                            ? AppColors.orange
                            : AppColors.textBody,
                      ),
                    ),
                    const Spacer(),
                    if (_sortBy == option)
                      const Icon(
                        Icons.check_rounded,
                        color: AppColors.orange,
                        size:  AppSizes.iconMd,
                      ),
                  ],
                ),
              ),
            )),
            const SizedBox(height: AppSizes.md),
          ],
        ),
      ),
    );
  }
}

// ── Filter Panel ──────────────────────────────────────────────────────────────

class _FilterPanel extends StatelessWidget {
  const _FilterPanel({
    required this.maxPrice,
    required this.minRating,
    required this.sortBy,
    required this.sortOptions,
    required this.onMaxPriceChanged,
    required this.onRatingChanged,
    required this.onSortChanged,
    required this.onReset,
  });

  final double            maxPrice;
  final int?              minRating;
  final String            sortBy;
  final List<String>      sortOptions;
  final ValueChanged<double>  onMaxPriceChanged;
  final ValueChanged<int?>    onRatingChanged;
  final ValueChanged<String?> onSortChanged;
  final VoidCallback          onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      color:   AppColors.backgroundCard,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        AppSizes.md,
        AppSizes.screenPadding,
        AppSizes.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Price range
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Max Price',
                style: TextStyle(
                  fontSize:   AppSizes.fontSm,
                  fontWeight: FontWeight.w700,
                  color:      AppColors.green,
                ),
              ),
              Text(
                maxPrice >= 5000
                    ? 'Any price'
                    : 'GH₵${maxPrice.toInt()}',
                style: const TextStyle(
                  fontSize:   AppSizes.fontSm,
                  fontWeight: FontWeight.w700,
                  color:      AppColors.orange,
                ),
              ),
            ],
          ),
          Slider(
            value:    maxPrice,
            min:      0,
            max:      5000,
            divisions: 50,
            activeColor:   AppColors.orange,
            inactiveColor: AppColors.border,
            onChanged: onMaxPriceChanged,
          ),

          // Rating filter
          const Text(
            'Minimum Rating',
            style: TextStyle(
              fontSize:   AppSizes.fontSm,
              fontWeight: FontWeight.w700,
              color:      AppColors.green,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Row(
            children: [null, 3, 4, 5].map((rating) {
              final selected = minRating == rating;
              return GestureDetector(
                onTap: () => onRatingChanged(rating),
                child: Container(
                  margin: const EdgeInsets.only(right: AppSizes.sm),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.md,
                    vertical:   AppSizes.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.orange
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    border: Border.all(
                      color: selected
                          ? AppColors.orange
                          : AppColors.border,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    rating == null ? 'Any' : '$rating+ ★',
                    style: TextStyle(
                      fontSize:   AppSizes.fontSm,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: AppSizes.md),

          // Reset button
          GestureDetector(
            onTap: onReset,
            child: const Text(
              'Reset Filters',
              style: TextStyle(
                fontSize:   AppSizes.fontSm,
                fontWeight: FontWeight.w700,
                color:      AppColors.orange,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🔍', style: TextStyle(fontSize: 48)),
          SizedBox(height: AppSizes.md),
          Text(
            'No services found',
            style: TextStyle(
              fontSize:   AppSizes.fontLg,
              fontWeight: FontWeight.w800,
              color:      AppColors.green,
            ),
          ),
          SizedBox(height: AppSizes.xs),
          Text(
            'Try adjusting your filters or search term',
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
