import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../navigation/app_router.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';
import '../../../models/order_model.dart';
import '../../../models/service_model.dart';
import '../../auth/providers/auth_provider.dart';

class HustlerDashboardScreen extends ConsumerStatefulWidget {
  const HustlerDashboardScreen({super.key});

  @override
  ConsumerState<HustlerDashboardScreen> createState() =>
      _HustlerDashboardScreenState();
}

class _HustlerDashboardScreenState
    extends ConsumerState<HustlerDashboardScreen>
    with SingleTickerProviderStateMixin {

  int _currentNavIndex = 0;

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

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':   return AppColors.success;
      case 'in_progress': return AppColors.orange;
      case 'cancelled':   return AppColors.error;
      default:            return AppColors.info;
    }
  }

  void _showWithdrawSheet(BuildContext context, double earned, String uid, String name) {
    final amountCtrl = TextEditingController();
    final momoCtrl   = TextEditingController();
    bool  sending    = false;

    showModalBottomSheet(
      context:       context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> submit() async {
            final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
            final momo   = momoCtrl.text.trim();
            if (amount <= 0 || momo.isEmpty) return;
            if (amount > earned) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Amount exceeds your balance.'),
                backgroundColor: AppColors.error,
              ));
              return;
            }
            setSheetState(() => sending = true);
            await FirebaseFirestore.instance.collection('withdrawals').add({
              'hustlerId':   uid,
              'hustlerName': name,
              'amount':      amount,
              'momoNumber':  momo,
              'status':      'pending',
              'createdAt':   FieldValue.serverTimestamp(),
            });
            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text(
                  'Withdrawal request submitted! Processed within 24 hours.',
                ),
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
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  'Withdraw Earnings',
                  style: TextStyle(
                    fontSize:   AppSizes.fontLg,
                    fontWeight: FontWeight.w900,
                    color:      AppColors.green,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  'Available balance: GH₵${earned.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: AppSizes.fontSm,
                    color:    AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                TextField(
                  controller:   amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText:   'Amount (GH₵)',
                    prefixIcon:  Icon(Icons.account_balance_wallet_outlined),
                  ),
                ),
                const SizedBox(height: AppSizes.md),
                TextField(
                  controller:   momoCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText:  'MTN MoMo / Telecel Cash Number',
                    prefixIcon: Icon(Icons.phone_outlined),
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
                              strokeWidth: 2,
                              color:       Colors.white,
                            ),
                          )
                        : const Text(
                            'Confirm Withdrawal',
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
    final userAsync = ref.watch(currentUserProvider);
    final uid       = AuthService().currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addService),
        backgroundColor: AppColors.orange,
        icon:  const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Service',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color:      Colors.white,
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentNavIndex,
        onTap:        _onNavTap,
        type:         BottomNavigationBarType.fixed,
        selectedItemColor:   AppColors.orange,
        unselectedItemColor: AppColors.textMuted,
        backgroundColor:     AppColors.backgroundCard,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon:  Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon:  Icon(Icons.storefront_outlined),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon:  Icon(Icons.chat_bubble_outline_rounded),
            label: 'Inbox',
          ),
          BottomNavigationBarItem(
            icon:  Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Header ───────────────────────────────────────────────
                  Container(
                    width:   double.infinity,
                    color:   AppColors.green,
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      AppSizes.xl,
                      AppSizes.screenPadding,
                      AppSizes.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => context.go(AppRoutes.home),
                              child: Container(
                                width:  36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color:        Colors.white12,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radiusMd,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size:  AppSizes.iconSm,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.md),
                            const Expanded(
                              child: Text(
                                'Hustler Dashboard',
                                style: TextStyle(
                                  fontSize:   AppSizes.fontLg,
                                  fontWeight: FontWeight.w900,
                                  color:      Colors.white,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context.push(AppRoutes.myProfile),
                              child: Container(
                                width:  36,
                                height: 36,
                                decoration: const BoxDecoration(
                                  color: AppColors.orange,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    userAsync.value?['firstName'] != null
                                        ? (userAsync.value!['firstName'] as String)[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      fontSize:   12,
                                      fontWeight: FontWeight.w900,
                                      color:      Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.sm),
                        Text(
                          'Hey, ${userAsync.value?['firstName'] ?? 'Hustler'} 👋',
                          style: const TextStyle(
                            fontSize:   AppSizes.fontXl,
                            fontWeight: FontWeight.w900,
                            color:      Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Here\'s how your hustle is doing',
                          style: TextStyle(
                            fontSize: AppSizes.fontSm,
                            color:    Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Stats Cards ──────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    child: userAsync.when(
                      loading: () => const SizedBox(
                        height: 90,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.green,
                          ),
                        ),
                      ),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (userData) {
                        final earned = ((userData?['earned'] as num?) ?? 0).toDouble();
                        final hustlerName = userData?['fullName'] as String? ?? '';
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    label: 'Earned',
                                    value: 'GH₵${earned.toStringAsFixed(0)}',
                                    icon:  Icons.account_balance_wallet_outlined,
                                    color: AppColors.orange,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.md),
                                Expanded(
                                  child: _StatCard(
                                    label: 'Completed',
                                    value: '${(userData?['completed'] as int?) ?? 0}',
                                    icon:  Icons.check_circle_outline_rounded,
                                    color: AppColors.success,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.md),
                                Expanded(
                                  child: _StatCard(
                                    label: 'Rating',
                                    value: ((userData?['rating'] as num?) ?? 0.0)
                                        .toStringAsFixed(1),
                                    icon:  Icons.star_outline_rounded,
                                    color: AppColors.orange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSizes.md),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => _showWithdrawSheet(
                                  context, earned, uid, hustlerName,
                                ),
                                icon:  const Icon(
                                  Icons.account_balance_outlined,
                                  size: AppSizes.iconSm,
                                ),
                                label: const Text('Withdraw Earnings'),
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
                        );
                      },
                    ),
                  ),

                  // ── Recent Orders ────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.screenPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Recent Orders',
                          style: TextStyle(
                            fontSize:   AppSizes.fontLg,
                            fontWeight: FontWeight.w800,
                            color:      AppColors.green,
                          ),
                        ),
                        const SizedBox(height: AppSizes.md),

                        // Live orders from Firestore
                        Consumer(
                          builder: (context, ref, _) {
                            return StreamBuilder<List<OrderModel>>(
                              stream: FirestoreService().streamSellerOrders(uid),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.orange,
                                    ),
                                  );
                                }
                                final orders = snapshot.data ?? [];
                                if (orders.isEmpty) {
                                  return Container(
                                    padding: const EdgeInsets.all(AppSizes.lg),
                                    decoration: BoxDecoration(
                                      color: AppColors.backgroundCard,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radiusMd,
                                      ),
                                      border: Border.all(
                                        color: AppColors.border,
                                        width: .5,
                                      ),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'No orders yet',
                                        style: TextStyle(
                                          color:    AppColors.textMuted,
                                          fontSize: AppSizes.fontBase,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                return Column(
                                  children: orders.take(5).map((order) =>
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSizes.sm,
                                      ),
                                      child: _OrderCard(
                                        order:       order,
                                        statusColor: _statusColor(order.status),
                                        statusLabel: _capitalize(
                                          order.status.replaceAll('_', ' '),
                                        ),
                                        onUpdateStatus: (newStatus) async {
                                          await FirestoreService()
                                              .updateOrderStatus(order.id, newStatus);
                                        },
                                      ),
                                    ),
                                  ).toList(),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSizes.xl),

                  // ── My Services ──────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.screenPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'My Services',
                          style: TextStyle(
                            fontSize:   AppSizes.fontLg,
                            fontWeight: FontWeight.w800,
                            color:      AppColors.green,
                          ),
                        ),
                        const SizedBox(height: AppSizes.md),
                        StreamBuilder<List<ServiceModel>>(
                          stream: FirestoreService().streamSellerServices(uid),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.orange,
                                ),
                              );
                            }
                            final services = snapshot.data ?? [];
                            if (services.isEmpty) {
                              return Container(
                                padding: const EdgeInsets.all(AppSizes.lg),
                                decoration: BoxDecoration(
                                  color: AppColors.backgroundCard,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radiusMd,
                                  ),
                                  border: Border.all(
                                    color: AppColors.border,
                                    width: .5,
                                  ),
                                ),
                                child: const Center(
                                  child: Text(
                                    'No services listed yet',
                                    style: TextStyle(
                                      color:    AppColors.textMuted,
                                      fontSize: AppSizes.fontBase,
                                    ),
                                  ),
                                ),
                              );
                            }
                            return Column(
                              children: services.map((service) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSizes.sm,
                                ),
                                child: _ServiceTile(service: service),
                              )).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSizes.xxxl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Service Tile ──────────────────────────────────────────────────────────────

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.service});
  final ServiceModel service;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.border, width: .5),
      ),
      child: Row(
        children: [
          Container(
            width:  40,
            height: 40,
            decoration: BoxDecoration(
              color:        AppColors.greenLight,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            child: const Icon(
              Icons.storefront_outlined,
              color: AppColors.green,
              size:  AppSizes.iconMd,
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.title,
                  style: const TextStyle(
                    fontSize:   AppSizes.fontBase,
                    fontWeight: FontWeight.w700,
                    color:      AppColors.textBody,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  service.category,
                  style: const TextStyle(
                    fontSize: AppSizes.fontXs,
                    color:    AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                service.formattedPrice,
                style: const TextStyle(
                  fontSize:   AppSizes.fontBase,
                  fontWeight: FontWeight.w800,
                  color:      AppColors.orange,
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () => context.push(
                  AppRoutes.editService,
                  extra: service,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.sm,
                    vertical:   2,
                  ),
                  decoration: BoxDecoration(
                    color:        AppColors.orangeLight,
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                  child: const Text(
                    'Edit',
                    style: TextStyle(
                      fontSize:   AppSizes.fontXs,
                      fontWeight: FontWeight.w700,
                      color:      AppColors.orange,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Stat Card ─────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String   label;
  final String   value;
  final IconData icon;
  final Color    color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border, width: .5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSizes.iconMd, color: color),
          const SizedBox(height: AppSizes.sm),
          Text(
            value,
            style: TextStyle(
              fontSize:   AppSizes.fontXl,
              fontWeight: FontWeight.w900,
              color:      color,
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
      ),
    );
  }
}

// ── Order Card ────────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.statusColor,
    required this.statusLabel,
    required this.onUpdateStatus,
  });

  final OrderModel order;
  final Color      statusColor;
  final String     statusLabel;
  final Future<void> Function(String newStatus) onUpdateStatus;

  String get _initials {
    final parts = order.buyerName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return order.buyerName.isNotEmpty ? order.buyerName[0].toUpperCase() : 'U';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.border, width: .5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width:  40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFF6c5ce7),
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

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.buyerName,
                      style: const TextStyle(
                        fontSize:   AppSizes.fontBase,
                        fontWeight: FontWeight.w700,
                        color:      AppColors.textBody,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.serviceName} · ${order.package}',
                      style: const TextStyle(
                        fontSize: AppSizes.fontXs,
                        color:    AppColors.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Price + status badge
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    order.formattedTotal,
                    style: const TextStyle(
                      fontSize:   AppSizes.fontBase,
                      fontWeight: FontWeight.w800,
                      color:      AppColors.orange,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.sm,
                      vertical:   2,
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
            ],
          ),

          // Status action buttons — only shown when order can progress
          if (order.isPending || order.isInProgress) ...[
            const SizedBox(height: AppSizes.sm),
            Row(
              children: [
                if (order.isPending)
                  Expanded(
                    child: _StatusButton(
                      label:   'Accept Order',
                      color:   AppColors.orange,
                      onTap:   () => onUpdateStatus('in_progress'),
                    ),
                  ),
                if (order.isInProgress)
                  Expanded(
                    child: _StatusButton(
                      label:   'Mark Completed',
                      color:   AppColors.success,
                      onTap:   () => onUpdateStatus('completed'),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusButton extends StatefulWidget {
  const _StatusButton({
    required this.label,
    required this.color,
    required this.onTap,
  });
  final String     label;
  final Color      color;
  final Future<void> Function() onTap;

  @override
  State<_StatusButton> createState() => _StatusButtonState();
}

class _StatusButtonState extends State<_StatusButton> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _loading ? null : () async {
        setState(() => _loading = true);
        await widget.onTap();
        if (mounted) setState(() => _loading = false);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSizes.xs + 2,
        ),
        decoration: BoxDecoration(
          color:        widget.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(color: widget.color.withValues(alpha: 0.3)),
        ),
        child: Center(
          child: _loading
              ? SizedBox(
                  width:  14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color:       widget.color,
                  ),
                )
              : Text(
                  widget.label,
                  style: TextStyle(
                    fontSize:   AppSizes.fontXs,
                    fontWeight: FontWeight.w700,
                    color:      widget.color,
                  ),
                ),
        ),
      ),
    );
  }
}
