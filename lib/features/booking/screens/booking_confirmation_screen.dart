import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../navigation/app_router.dart';

class BookingConfirmationScreen extends StatefulWidget {
  const BookingConfirmationScreen({
    super.key,
    required this.orderData,
  });

  final Map<String, dynamic> orderData;

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _animController;
  late Animation<double>   _scaleAnim;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve:  const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve:  const Interval(0.3, 1.0, curve: Curves.easeIn),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end:   Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve:  const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // Pull order data with fallbacks
  String get _serviceName =>
      widget.orderData['title'] as String? ?? 'Graphic Design';
  String get _hustlerName =>
      widget.orderData['seller'] as String? ?? 'Nana Kojo';
  String get _price =>
      widget.orderData['price'] as String? ?? 'GH₵50';
  String get _orderId =>
      widget.orderData['orderId'] as String? ??
      'HV-${DateTime.now().millisecondsSinceEpoch % 100000}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [

            // ── Green Hero ────────────────────────────────────────────────
            Container(
              width:   double.infinity,
              color:   AppColors.green,
              padding: EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                MediaQuery.of(context).padding.top + AppSizes.xl,
                AppSizes.screenPadding,
                AppSizes.xxxl,
              ),
              child: Column(
                children: [

                  // Animated success icon
                  ScaleTransition(
                    scale: _scaleAnim,
                    child: const Center(
                      child: SizedBox(
                        width:  72,
                        height: 72,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.orange,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '🎉',
                              style: TextStyle(fontSize: 34),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSizes.lg),

                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Column(
                      children: [
                        const Text(
                          AppStrings.bookingConfirmed,
                          style: TextStyle(
                            fontSize:   AppSizes.fontXxl,
                            fontWeight: FontWeight.w900,
                            color:      Colors.white,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          'Your order has been placed.\n$_hustlerName has been notified.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: AppSizes.fontBase,
                            color:    Colors.white70,
                            height:   1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Body ──────────────────────────────────────────────────────
            FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.screenPadding),
                  child: Column(
                    children: [

                      // ── Order Summary Card ────────────────────────────
                      _SectionCard(
                        title: AppStrings.orderSummary,
                        child: Column(
                          children: [
                            _OrderRow(
                              label: 'Service',
                              value: _serviceName,
                            ),
                            _OrderRow(
                              label: 'Hustler',
                              value: _hustlerName,
                            ),
                            const _OrderRow(
                              label: 'Package',
                              value: 'Standard · 5–10 days',
                            ),
                            _OrderRow(
                              label: 'Order ID',
                              value: _orderId,
                              valueColor: AppColors.textMuted,
                            ),
                            _OrderRow(
                              label:      'Total Paid',
                              value:      _price,
                              valueColor: AppColors.orange,
                              isLast:     true,
                              bold:       true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSizes.md),

                      // ── What Happens Next ─────────────────────────────
                      const _SectionCard(
                        title: AppStrings.whatHappensNext,
                        child: Column(
                          children: [
                            _StepItem(
                              number:      1,
                              title:       'Order Placed',
                              description: 'Payment secured in escrow',
                              status:      _StepStatus.done,
                            ),
                            _StepConnector(),
                            _StepItem(
                              number:      2,
                              title:       'Hustler Accepts',
                              description: 'Hustler confirms within 24 hours',
                              status:      _StepStatus.active,
                            ),
                            _StepConnector(),
                            _StepItem(
                              number:      3,
                              title:       'Work Delivered',
                              description: 'Review and approve the delivery',
                              status:      _StepStatus.idle,
                            ),
                            _StepConnector(),
                            _StepItem(
                              number:      4,
                              title:       'Payment Released',
                              description: 'Funds released to hustler on approval',
                              status:      _StepStatus.idle,
                              isLast:      true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSizes.lg),

                      // ── Action Buttons ────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final id = _orderId;
                            if (id.isNotEmpty && !id.startsWith('HV-')) {
                              context.push('/track-order/$id');
                            } else {
                              context.go(AppRoutes.home);
                            }
                          },
                          child: const Text(AppStrings.trackOrder),
                        ),
                      ),

                      const SizedBox(height: AppSizes.sm),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            final sellerId   = widget.orderData['sellerId']   as String? ?? '';
                            final sellerName = widget.orderData['sellerName'] as String? ?? _hustlerName;
                            final buyerUid   = widget.orderData['buyerId']    as String? ?? '';
                            final convId     = '${buyerUid}_$sellerId';
                            if (sellerId.isNotEmpty) {
                              context.push('/inbox/$convId', extra: {
                                'sellerId':   sellerId,
                                'sellerName': sellerName,
                              });
                            }
                          },
                          child: Text('Message $_hustlerName'),
                        ),
                      ),

                      const SizedBox(height: AppSizes.xl),
                    ],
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

// ── Section Card ──────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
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

// ── Order Row ─────────────────────────────────────────────────────────────────

class _OrderRow extends StatelessWidget {
  const _OrderRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isLast  = false,
    this.bold    = false,
  });

  final String  label;
  final String  value;
  final Color?  valueColor;
  final bool    isLast;
  final bool    bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(
                  color: AppColors.borderLight,
                  width: .5,
                ),
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: AppSizes.fontSm,
              color:    AppColors.textMuted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize:   AppSizes.fontSm,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              color:      valueColor ?? AppColors.green,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Step Item ─────────────────────────────────────────────────────────────────

enum _StepStatus { done, active, idle }

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.number,
    required this.title,
    required this.description,
    required this.status,
    this.isLast = false,
  });

  final int         number;
  final String      title;
  final String      description;
  final _StepStatus status;
  final bool        isLast;

  Color get _dotColor {
    switch (status) {
      case _StepStatus.done:   return AppColors.green;
      case _StepStatus.active: return AppColors.orange;
      case _StepStatus.idle:   return const Color(0xFFCCCCCC);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Step dot
        Container(
          width:  26,
          height: 26,
          decoration: BoxDecoration(
            color: _dotColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: status == _StepStatus.done
                ? const Icon(
                    Icons.check_rounded,
                    size:  14,
                    color: Colors.white,
                  )
                : Text(
                    '$number',
                    style: const TextStyle(
                      fontSize:   10,
                      fontWeight: FontWeight.w800,
                      color:      Colors.white,
                    ),
                  ),
          ),
        ),

        const SizedBox(width: AppSizes.md),

        // Step text
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize:   AppSizes.fontBase,
                  fontWeight: FontWeight.w800,
                  color: status == _StepStatus.idle
                      ? AppColors.textMuted
                      : AppColors.green,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  fontSize: AppSizes.fontSm,
                  color:    AppColors.textMuted,
                  height:   1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  const _StepConnector();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left:   12,
        top:    4,
        bottom: 4,
      ),
      child: Container(
        width:  2,
        height: 18,
        color:  AppColors.borderLight,
      ),
    );
  }
}