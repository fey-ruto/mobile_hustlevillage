import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../services/firestore_service.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {

  final _searchController = TextEditingController();
  String _searchQuery    = '';
  int    _selectedFilter = 0;
  final  _filters        = ['All', 'Unread', 'Orders'];
  final  _uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Header ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.lg,
                AppSizes.screenPadding,
                AppSizes.sm,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.backgroundCard,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(
                            color: AppColors.border, width: 1.5),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: AppSizes.iconSm, color: AppColors.green),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  const Expanded(
                    child: Text(AppStrings.messages,
                        style: TextStyle(
                            fontSize:   AppSizes.fontXxl,
                            fontWeight: FontWeight.w900,
                            color:      AppColors.green)),
                  ),
                ],
              ),
            ),

            // ── Search ───────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.screenPadding,
                  vertical:   AppSizes.sm),
              child: TextField(
                controller: _searchController,
                onChanged:  (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText:   AppStrings.searchConversations,
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textMuted, size: AppSizes.iconMd),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          child: const Icon(Icons.close_rounded,
                              color: AppColors.textMuted,
                              size:  AppSizes.iconMd),
                        )
                      : null,
                ),
              ),
            ),

            // ── Filter chips ─────────────────────────────────────────────────
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.screenPadding),
                itemCount:        _filters.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSizes.sm),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => setState(() => _selectedFilter = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.lg,
                        vertical:   AppSizes.xs + 2),
                    decoration: BoxDecoration(
                      color: _selectedFilter == i
                          ? AppColors.green
                          : AppColors.backgroundCard,
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusFull),
                      border: Border.all(
                        color: _selectedFilter == i
                            ? AppColors.green
                            : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: Text(_filters[i],
                        style: TextStyle(
                          fontSize:   AppSizes.fontSm,
                          fontWeight: FontWeight.w700,
                          color: _selectedFilter == i
                              ? Colors.white
                              : AppColors.textMuted,
                        )),
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSizes.sm),

            // ── Live conversation list ────────────────────────────────────────
            Expanded(
              child: _uid.isEmpty
                  ? const _EmptyState()
                  : StreamBuilder<List<Map<String, dynamic>>>(
                      stream:
                          FirestoreService().streamConversations(_uid),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                                color: AppColors.orange),
                          );
                        }

                        var threads = snapshot.data ?? [];

                        // Search filter
                        if (_searchQuery.isNotEmpty) {
                          threads = threads.where((t) {
                            final other = _uid == t['buyerId']
                                ? (t['sellerName'] as String? ?? '')
                                : (t['buyerName']  as String? ?? '');
                            return other
                                .toLowerCase()
                                .contains(_searchQuery.toLowerCase());
                          }).toList();
                        }

                        // Unread filter
                        if (_selectedFilter == 1) {
                          threads = threads
                              .where((t) =>
                                  (t['unreadCount'] as int? ?? 0) > 0)
                              .toList();
                        }

                        if (threads.isEmpty) return const _EmptyState();

                        return ListView.builder(
                          physics:   const BouncingScrollPhysics(),
                          itemCount: threads.length,
                          itemBuilder: (context, i) {
                            final t         = threads[i];
                            final isMe      = _uid == t['buyerId'];
                            final otherName = isMe
                                ? t['sellerName'] as String? ?? 'User'
                                : t['buyerName']  as String? ?? 'User';
                            final preview = t['lastMessage'] as String? ?? '';
                            final unread  = t['unreadCount'] as int? ?? 0;

                            final parts = otherName.trim().split(' ');
                            final initials = parts.length >= 2
                                ? '${parts[0][0]}${parts[1][0]}'
                                    .toUpperCase()
                                : otherName.isNotEmpty
                                    ? otherName[0].toUpperCase()
                                    : 'U';

                            return _ThreadTile(
                              initials: initials,
                              name:     otherName,
                              preview:  preview,
                              unread:   unread,
                              onTap: () =>
                                  context.push('/inbox/${t['id']}'),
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
}

// ── Thread Tile ───────────────────────────────────────────────────────────────

class _ThreadTile extends StatelessWidget {
  const _ThreadTile({
    required this.initials,
    required this.name,
    required this.preview,
    required this.unread,
    required this.onTap,
  });

  final String       initials;
  final String       name;
  final String       preview;
  final int          unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasUnread = unread > 0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.screenPadding, vertical: AppSizes.md),
        decoration: BoxDecoration(
          color: hasUnread
              ? AppColors.orangeLight.withValues(alpha: 0.35)
              : AppColors.backgroundCard,
          border: const Border(
            bottom:
                BorderSide(color: AppColors.borderLight, width: .5),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46, height: 46,
              decoration: const BoxDecoration(
                  color: AppColors.green, shape: BoxShape.circle),
              child: Center(
                child: Text(initials,
                    style: const TextStyle(
                        fontSize:   14,
                        fontWeight: FontWeight.w800,
                        color:      Colors.white)),
              ),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: TextStyle(
                        fontSize:   AppSizes.fontBase,
                        fontWeight: hasUnread
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: AppColors.green,
                      )),
                  const SizedBox(height: 3),
                  Text(preview,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize:   AppSizes.fontSm,
                        fontWeight: hasUnread
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: hasUnread
                            ? AppColors.textBody
                            : AppColors.textMuted,
                      )),
                ],
              ),
            ),
            if (hasUnread)
              Container(
                width: 22, height: 22,
                decoration: const BoxDecoration(
                    color: AppColors.orange, shape: BoxShape.circle),
                child: Center(
                  child: Text('$unread',
                      style: const TextStyle(
                          fontSize:   10,
                          fontWeight: FontWeight.w800,
                          color:      Colors.white)),
                ),
              ),
          ],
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
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('💬', style: TextStyle(fontSize: 48)),
          SizedBox(height: AppSizes.md),
          Text('No conversations yet',
              style: TextStyle(
                  fontSize:   AppSizes.fontLg,
                  fontWeight: FontWeight.w800,
                  color:      AppColors.green)),
          SizedBox(height: AppSizes.xs),
          Text('Start a conversation by messaging a hustler',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: AppSizes.fontSm, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
