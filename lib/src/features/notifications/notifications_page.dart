import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/models/inbox_notif.dart';
import '../../core/providers/inbox_provider.dart';
import '../../core/theme.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InboxProvider>().markAllRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      body: CustomScrollView(
        slivers: [
          // ── AppBar ────────────────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.of(context).background,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => context.pop(),
            ),
            title: Text(
              'Notifications',
              style: TextStyle(
                color: AppColors.of(context).textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              Consumer<InboxProvider>(
                builder: (_, inbox, _) => inbox.all.isEmpty
                    ? const SizedBox.shrink()
                    : TextButton(
                        onPressed: inbox.clearAll,
                        child: Text(
                          'Tout effacer',
                          style: TextStyle(
                            color: AppColors.of(context).textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppColors.of(context).divider),
            ),
          ),

          // ── Content ───────────────────────────────────────────────────────
          Consumer<InboxProvider>(
            builder: (_, inbox, _) {
              final notifs = inbox.all;

              if (notifs.isEmpty) {
                return const SliverFillRemaining(
                  child: _EmptyState(),
                );
              }

              // Group by date label
              final groups = _groupByDate(notifs);

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final item = groups[i];
                      if (item is String) {
                        return _DateHeader(label: item);
                      }
                      final notif = item as InAppNotif;
                      return Dismissible(
                        key: ValueKey(notif.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: AppColors.red.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.red,
                          ),
                        ),
                        onDismissed: (_) => _removeOne(context, notif.id),
                        child: _NotifTile(notif: notif)
                            .animate(
                              delay: Duration(
                                  milliseconds: (i * 40).clamp(0, 300)),
                            )
                            .fade(duration: 300.ms)
                            .slideX(begin: 0.05, end: 0),
                      );
                    },
                    childCount: groups.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Groups notifications with date-label separators.
  List<dynamic> _groupByDate(List<InAppNotif> notifs) {
    final result = <dynamic>[];
    String? lastLabel;
    for (final n in notifs) {
      final label = _dateLabel(n.createdAt);
      if (label != lastLabel) {
        result.add(label);
        lastLabel = label;
      }
      result.add(n);
    }
    return result;
  }

  String _dateLabel(DateTime dt) {
    final now   = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d     = DateTime(dt.year, dt.month, dt.day);
    final diff  = today.difference(d).inDays;
    if (diff == 0) return "Aujourd'hui";
    if (diff == 1) return 'Hier';
    if (diff < 7)  return 'Cette semaine';
    return 'Plus ancien';
  }

  Future<void> _removeOne(BuildContext context, String id) async {
    final inbox = context.read<InboxProvider>();
    inbox.all; // trigger rebuild
    final updated = inbox.all.where((n) => n.id != id).toList();
    await inbox.clearAll();
    for (final n in updated) {
      await inbox.add(n);
    }
  }
}

// ── Date group header ─────────────────────────────────────────────────────────
class _DateHeader extends StatelessWidget {
  final String label;
  const _DateHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.of(context).textSecondary,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ── Notification tile ─────────────────────────────────────────────────────────
class _NotifTile extends StatelessWidget {
  final InAppNotif notif;
  const _NotifTile({required this.notif});

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _style(notif.type);
    final timeStr = _formatTime(notif.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: notif.isRead
            ? AppColors.of(context).surface
            : AppColors.of(context).surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: notif.isRead
              ? AppColors.of(context).divider
              : color.withValues(alpha: 0.35),
          width: notif.isRead ? 1 : 1.5,
        ),
        boxShadow: notif.isRead
            ? null
            : [
                BoxShadow(
                  color: color.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: notif.isRead
                                ? FontWeight.w600
                                : FontWeight.w700,
                            color: AppColors.of(context).textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (!notif.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif.body,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.of(context).textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    timeStr,
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.of(context).textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static (Color, IconData) _style(NotifType type) => switch (type) {
    NotifType.health => (AppColors.orange, Icons.warning_amber_rounded),
    NotifType.meal   => (AppColors.primary, Icons.restaurant_menu_rounded),
    NotifType.tip    => (const Color(0xFF4A90D9), Icons.lightbulb_outline_rounded),
    NotifType.plan   => (AppColors.primary, Icons.calendar_today_outlined),
  };

  static String _formatTime(DateTime dt) {
    final now  = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1)  return "À l'instant";
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24)   return 'Il y a ${diff.inHours}h';
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month} à $h:$m';
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Aucune notification',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.of(context).textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vos alertes santé, rappels de repas\net conseils nutritionnels apparaîtront ici.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.of(context).textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ).animate().fade(duration: 500.ms).slideY(begin: 0.08, end: 0),
    );
  }
}
