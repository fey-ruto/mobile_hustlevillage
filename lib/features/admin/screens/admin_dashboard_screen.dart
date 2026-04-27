import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../navigation/app_router.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../services/firestore_service.dart';
import '../../../models/user_model.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {

  int    _selectedTab    = 0;
  String _searchQuery    = '';
  final  _searchController = TextEditingController();

  late AnimationController _animController;
  late Animation<double>   _fadeAnim;

  final List<String> _tabs = [
    'All Users',
    'Hustlers',
    'Buyers',
    'Services',
    'Reports',
  ];

  Map<String, dynamic> _kpis = {
    'totalUsers': '-', 'userChange': '',
    'services':   '-', 'serviceChange': '',
    'hustlers':   '-', 'hustlerChange': '',
    'transactions': '-', 'txnChange': '',
  };

  List<Map<String, dynamic>> _categories = [];


  Future<void> _loadKpis() async {
    try {
      final db = FirebaseFirestore.instance;

      // Use .get() + .docs.length — works on all Firestore plans, no index needed
      final results = await Future.wait([
        db.collection('users').get(),
        db.collection('services').where('active', isEqualTo: true).get(),
        db.collection('users').where('role', isEqualTo: 'hustler').get(),
        db.collection('orders').get(),
      ]);

      final usersSnap    = results[0];
      final servicesSnap = results[1];
      final hustlersSnap = results[2];
      final ordersSnap   = results[3];

      final totalUsers    = usersSnap.docs.length;
      final totalServices = servicesSnap.docs.length;
      final totalHustlers = hustlersSnap.docs.length;
      final totalOrders   = ordersSnap.docs.length;

      // Category breakdown from active services
      const categoryDefs = [
        {'name': 'Design & Creative', 'color': AppColors.orange},
        {'name': 'Tutoring',          'color': AppColors.green},
        {'name': 'Tech & Dev',        'color': AppColors.info},
        {'name': 'Food & Baking',     'color': Color(0xFF7c3aed)},
        {'name': 'Events & Music',    'color': Color(0xFF00b894)},
      ];
      final counts = <String, int>{};
      for (final doc in servicesSnap.docs) {
        final cat = (doc.data()['category'] as String?) ?? 'Other';
        counts[cat] = (counts[cat] ?? 0) + 1;
      }
      final categories = categoryDefs.map((def) {
        final name  = def['name'] as String;
        final count = counts[name] ?? 0;
        return {
          'name':     name,
          'count':    count,
          'progress': totalServices > 0 ? count / totalServices : 0.0,
          'color':    def['color'],
        };
      }).toList();

      if (!mounted) return;
      setState(() {
        _kpis = {
          'totalUsers':    totalUsers,
          'userChange':    '$totalHustlers hustlers · ${totalUsers - totalHustlers} buyers',
          'services':      totalServices,
          'serviceChange': 'active listings',
          'hustlers':      totalHustlers,
          'hustlerChange': 'registered',
          'transactions':  totalOrders,
          'txnChange':     'total orders',
        };
        _categories = categories;
      });
    } catch (e, st) {
      debugPrint('Admin KPI load error: $e\n$st');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadKpis();
    _animController = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve:  Curves.easeIn,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.green,
      body: Column(
        children: [

          // ── Dark Green Header ───────────────────────────────────────────
          _AdminHeader(kpis: _kpis, onBellTap: () => _showNotificationsSheet(context)),

          // ── White Body ──────────────────────────────────────────────────
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color:        AppColors.background,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSizes.xl),
                ),
              ),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [

                    // ── Tabs ────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.screenPadding,
                        AppSizes.lg,
                        AppSizes.screenPadding,
                        AppSizes.sm,
                      ),
                      child: SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount:       _tabs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: AppSizes.sm),
                          itemBuilder: (context, i) => GestureDetector(
                            onTap: () =>
                                setState(() => _selectedTab = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.lg,
                                vertical:   AppSizes.xs + 2,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedTab == i
                                    ? AppColors.green
                                    : AppColors.backgroundCard,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusFull,
                                ),
                                border: Border.all(
                                  color: _selectedTab == i
                                      ? AppColors.green
                                      : AppColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                _tabs[i],
                                style: TextStyle(
                                  fontSize:   AppSizes.fontSm,
                                  fontWeight: FontWeight.w700,
                                  color: _selectedTab == i
                                      ? Colors.white
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // ── Scrollable Content ──────────────────────────────
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.screenPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            const SizedBox(height: AppSizes.md),

                            // Category breakdown
                            if (_selectedTab == 0 || _selectedTab == 3) ...[
                              const Text(
                                AppStrings.categoryBreakdown,
                                style: TextStyle(
                                  fontSize:   AppSizes.fontLg,
                                  fontWeight: FontWeight.w900,
                                  color:      AppColors.green,
                                ),
                              ),
                              const SizedBox(height: AppSizes.md),
                              ..._categories.map(
                                (cat) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSizes.sm,
                                  ),
                                  child: _CategoryBar(category: cat),
                                ),
                              ),
                              const SizedBox(height: AppSizes.lg),
                            ],

                            // Search bar
                            if (_selectedTab != 3 && _selectedTab != 4) ...[
                              TextField(
                                controller: _searchController,
                                onChanged: (v) =>
                                    setState(() => _searchQuery = v),
                                style: const TextStyle(
                                  fontSize: AppSizes.fontBase,
                                  color:    AppColors.textBody,
                                ),
                                decoration: InputDecoration(
                                  hintText:   'Search users…',
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    color: AppColors.textMuted,
                                    size:  AppSizes.iconMd,
                                  ),
                                  suffixIcon: _searchQuery.isNotEmpty
                                      ? GestureDetector(
                                          onTap: () {
                                            _searchController.clear();
                                            setState(
                                              () => _searchQuery = '',
                                            );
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

                              StreamBuilder<List<UserModel>>(
                                stream: FirestoreService().streamAllUsers(),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return const Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.orange,
                                      ),
                                    );
                                  }
                                  var users = snapshot.data ?? [];

                                  if (_selectedTab == 1) {
                                    users = users.where((u) => u.isHustler).toList();
                                  } else if (_selectedTab == 2) {
                                    users = users.where((u) => u.isBuyer).toList();
                                  }

                                  if (_searchQuery.isNotEmpty) {
                                    users = users
                                        .where((u) => u.fullName
                                            .toLowerCase()
                                            .contains(_searchQuery.toLowerCase()))
                                        .toList();
                                  }

                                  if (users.isEmpty) {
                                    return const Padding(
                                      padding: EdgeInsets.all(AppSizes.xxxl),
                                      child: Center(
                                        child: Text(
                                          'No users found',
                                          style: TextStyle(
                                            color:    AppColors.textMuted,
                                            fontSize: AppSizes.fontBase,
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${users.length} users found',
                                        style: const TextStyle(
                                          fontSize:   AppSizes.fontSm,
                                          fontWeight: FontWeight.w600,
                                          color:      AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: AppSizes.sm),
                                      ...users.map(
                                        (user) => Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: AppSizes.sm,
                                          ),
                                          child: _UserListTile(
                                            user: {
                                              'id':         user.uid,
                                              'name':       user.fullName,
                                              'initials':   user.initials,
                                              'color':      AppColors.orange,
                                              'role':       user.role,
                                              'university': user.university,
                                              'verified':   user.verified,
                                              'status':     'active',
                                            },
                                            onView: () => context.push(
                                              '/admin/user/${user.uid}',
                                            ),
                                            onBan: () => _showBanDialog({
                                              'id':   user.uid,
                                              'name': user.fullName,
                                            }),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],

                            // Reports placeholder
                            if (_selectedTab == 4)
                              const _ReportsPlaceholder(),

                            const SizedBox(height: AppSizes.xxxl),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        decoration: const BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.xl)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: AppSizes.lg),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
              ),
            ),
            const Text(
              'Platform Activity',
              style: TextStyle(
                fontSize:   AppSizes.fontLg,
                fontWeight: FontWeight.w900,
                color:      AppColors.green,
              ),
            ),
            const SizedBox(height: AppSizes.md),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('orders')
                    .orderBy('createdAt', descending: true)
                    .limit(10)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.orange),
                    );
                  }
                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No recent activity',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final data   = docs[i].data() as Map<String, dynamic>;
                      final buyer  = data['buyerName']   as String? ?? 'Unknown buyer';
                      final svc    = data['serviceName'] as String? ?? 'Unknown service';
                      final status = data['status']      as String? ?? 'pending';
                      final ts     = data['createdAt']   as Timestamp?;
                      final time   = ts != null
                          ? '${ts.toDate().day}/${ts.toDate().month} ${ts.toDate().hour}:${ts.toDate().minute.toString().padLeft(2, '0')}'
                          : '';
                      Color statusColor;
                      switch (status) {
                        case 'completed':   statusColor = AppColors.success; break;
                        case 'in_progress': statusColor = AppColors.orange;  break;
                        case 'cancelled':   statusColor = AppColors.error;   break;
                        default:            statusColor = AppColors.info;
                      }
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 36, height: 36,
                          decoration: const BoxDecoration(
                            color: AppColors.greenLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.receipt_long_rounded,
                            color: AppColors.green,
                            size:  AppSizes.iconSm,
                          ),
                        ),
                        title: Text(
                          svc,
                          style: const TextStyle(
                            fontSize:   AppSizes.fontSm,
                            fontWeight: FontWeight.w700,
                            color:      AppColors.textBody,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          'by $buyer · $time',
                          style: const TextStyle(
                            fontSize: AppSizes.fontXs,
                            color:    AppColors.textMuted,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.sm, vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:        statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                          ),
                          child: Text(
                            status.replaceAll('_', ' '),
                            style: TextStyle(
                              fontSize:   AppSizes.fontXs,
                              fontWeight: FontWeight.w700,
                              color:      statusColor,
                            ),
                          ),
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

  void _showBanDialog(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        ),
        title: Text(
          'Ban ${user['name']}?',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color:      AppColors.green,
          ),
        ),
        content: Text(
          'This will prevent ${user['name']} from '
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
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Ban User'),
          ),
        ],
      ),
    );
  }
}

// ── Admin Header ──────────────────────────────────────────────────────────────

class _AdminHeader extends StatelessWidget {
  const _AdminHeader({required this.kpis, required this.onBellTap});
  final Map<String, dynamic> kpis;
  final VoidCallback onBellTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color:   AppColors.green,
      padding: EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        MediaQuery.of(context).padding.top + AppSizes.md,
        AppSizes.screenPadding,
        AppSizes.xl,
      ),
      child: Column(
        children: [

          // Top row
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.appName,
                      style: TextStyle(
                        fontSize:   AppSizes.fontLg,
                        fontWeight: FontWeight.w900,
                        color:      Colors.white,
                      ),
                    ),
                    Text(
                      AppStrings.adminPanel,
                      style: TextStyle(
                        fontSize: AppSizes.fontXs,
                        color:    Colors.white38,
                      ),
                    ),
                  ],
                ),
              ),

              // Notification bell
              GestureDetector(
                onTap: onBellTap,
                child: Container(
                  width:  32,
                  height: 32,
                  margin: const EdgeInsets.only(right: AppSizes.sm),
                  decoration: const BoxDecoration(
                    color:  Colors.white12,
                    shape:  BoxShape.circle,
                  ),
                  child: Stack(
                    children: [
                      const Center(
                        child: Icon(
                          Icons.notifications_none_rounded,
                          color: Colors.white,
                          size:  AppSizes.iconSm,
                        ),
                      ),
                      Positioned(
                        top:   4,
                        right: 4,
                        child: Container(
                          width:  8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Admin avatar → taps to profile/sign-out
              GestureDetector(
                onTap: () => context.push(AppRoutes.myProfile),
                child: Container(
                  width:  32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'AD',
                      style: TextStyle(
                        fontSize:   9,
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

          // KPI grid
          GridView.count(
            crossAxisCount:   2,
            shrinkWrap:       true,
            physics:          const NeverScrollableScrollPhysics(),
            crossAxisSpacing: AppSizes.sm,
            mainAxisSpacing:  AppSizes.sm,
            childAspectRatio: 2.0,
            children: [
              _KpiCard(
                value:  '${kpis['totalUsers']}',
                label:  AppStrings.totalUsers,
                change: kpis['userChange'] as String,
              ),
              _KpiCard(
                value:  '${kpis['services']}',
                label:  AppStrings.totalServices,
                change: kpis['serviceChange'] as String,
              ),
              _KpiCard(
                value:  '${kpis['hustlers']}',
                label:  AppStrings.activeHustlers,
                change: kpis['hustlerChange'] as String,
              ),
              _KpiCard(
                value:  '${kpis['transactions']}',
                label:  AppStrings.totalTransactions,
                change: kpis['txnChange'] as String,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── KPI Card ──────────────────────────────────────────────────────────────────

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.value,
    required this.label,
    required this.change,
  });

  final String value;
  final String label;
  final String change;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color:        Colors.white12,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:  MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize:   AppSizes.fontXxl,
              fontWeight: FontWeight.w900,
              color:      Colors.white,
              height:     1.0,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: AppSizes.fontXs,
                  color:    Colors.white54,
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 3),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.sm,
                  vertical:   1,
                ),
                decoration: BoxDecoration(
                  color:        Colors.white12,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  change,
                  style: const TextStyle(
                    fontSize:   AppSizes.fontXs,
                    fontWeight: FontWeight.w700,
                    color:      Color(0xFF7FE5A1),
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

// ── Category Bar ──────────────────────────────────────────────────────────────

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.category});
  final Map<String, dynamic> category;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              category['name'] as String,
              style: const TextStyle(
                fontSize:   AppSizes.fontSm,
                fontWeight: FontWeight.w600,
                color:      AppColors.textBody,
              ),
            ),
            Text(
              '${category['count']} services',
              style: const TextStyle(
                fontSize: AppSizes.fontSm,
                color:    AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value:           category['progress'] as double,
            backgroundColor: AppColors.borderLight,
            valueColor:      AlwaysStoppedAnimation<Color>(
              category['color'] as Color,
            ),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

// ── User List Tile ────────────────────────────────────────────────────────────

class _UserListTile extends StatelessWidget {
  const _UserListTile({
    required this.user,
    required this.onView,
    required this.onBan,
  });

  final Map<String, dynamic> user;
  final VoidCallback          onView;
  final VoidCallback          onBan;

  @override
  Widget build(BuildContext context) {
    final isHustler = user['role'] == 'hustler';
    final isPending = user['status'] == 'pending';

    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.border, width: .5),
      ),
      child: Row(
        children: [

          // Avatar
          Container(
            width:  36,
            height: 36,
            decoration: BoxDecoration(
              color: user['color'] as Color,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user['initials'] as String,
                style: const TextStyle(
                  fontSize:   11,
                  fontWeight: FontWeight.w800,
                  color:      Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(width: AppSizes.md),

          // Name and role
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['name'] as String,
                  style: const TextStyle(
                    fontSize:   AppSizes.fontBase,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.green,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.sm,
                        vertical:   1,
                      ),
                      decoration: BoxDecoration(
                        color: isHustler
                            ? AppColors.orangeLight
                            : AppColors.greenLight,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusFull,
                        ),
                      ),
                      child: Text(
                        isHustler ? 'Hustler' : 'Buyer',
                        style: TextStyle(
                          fontSize:   AppSizes.fontXs,
                          fontWeight: FontWeight.w700,
                          color: isHustler
                              ? AppColors.orange
                              : AppColors.green,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.xs),
                    if (isPending)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.sm,
                          vertical:   1,
                        ),
                        decoration: BoxDecoration(
                          color:        AppColors.warningBg,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusFull,
                          ),
                        ),
                        child: const Text(
                          'Pending',
                          style: TextStyle(
                            fontSize:   AppSizes.fontXs,
                            fontWeight: FontWeight.w700,
                            color:      AppColors.warning,
                          ),
                        ),
                      ),
                    const SizedBox(width: AppSizes.xs),
                    Text(
                      user['university'] as String,
                      style: const TextStyle(
                        fontSize: AppSizes.fontXs,
                        color:    AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Action buttons
          Row(
            children: [
              GestureDetector(
                onTap: onView,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.sm,
                    vertical:   AppSizes.xs,
                  ),
                  decoration: BoxDecoration(
                    color:        AppColors.infoBg,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  ),
                  child: const Text(
                    'View',
                    style: TextStyle(
                      fontSize:   AppSizes.fontXs,
                      fontWeight: FontWeight.w800,
                      color:      AppColors.info,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.xs),
              GestureDetector(
                onTap: onBan,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.sm,
                    vertical:   AppSizes.xs,
                  ),
                  decoration: BoxDecoration(
                    color:        AppColors.errorBg,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  ),
                  child: const Text(
                    'Ban',
                    style: TextStyle(
                      fontSize:   AppSizes.fontXs,
                      fontWeight: FontWeight.w800,
                      color:      AppColors.error,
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

// ── Reports Placeholder ───────────────────────────────────────────────────────

class _ReportsPlaceholder extends StatelessWidget {
  const _ReportsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSizes.xxxl),
        child: Column(
          children: [
            Text('📊', style: TextStyle(fontSize: 48)),
            SizedBox(height: AppSizes.md),
            Text(
              'Reports Coming Soon',
              style: TextStyle(
                fontSize:   AppSizes.fontLg,
                fontWeight: FontWeight.w900,
                color:      AppColors.green,
              ),
            ),
            SizedBox(height: AppSizes.xs),
            Text(
              'Analytics and reports will be available here',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppSizes.fontSm,
                color:    AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}