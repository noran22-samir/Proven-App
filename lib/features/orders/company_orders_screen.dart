import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:proven/core/theme/app_palette.dart';
import 'package:proven/core/theme/app_ui.dart';
import 'package:proven/features/orders/orders_repository.dart';
import 'package:proven/features/projects/projects_repository.dart';
import 'package:proven/l10n/app_localizations.dart';

class CompanyOrdersScreen extends StatefulWidget {
  const CompanyOrdersScreen({super.key});

  @override
  State<CompanyOrdersScreen> createState() => _CompanyOrdersScreenState();
}

class _CompanyOrdersScreenState extends State<CompanyOrdersScreen> {
  late final Stream<List<Map<String, dynamic>>> _stream = OrdersRepository()
      .companyOrders();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _stream,
          builder: (context, snap) {
            if (snap.hasError) {
              return const _Notice(
                icon: Icons.cloud_off_rounded,
                text: 'Could not load your orders.\nCheck your internet.',
              );
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final orders = snap.data!;
            final spent = orders.fold<num>(
              0,
              (t, o) => t + (o['price'] is num ? o['price'] as num : 0),
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  children: [
                    Text(
                      l10n.myOrders,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: p.accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${orders.length}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: p.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(l10n.trackPurchases, style: TextStyle(color: p.muted)),
                const SizedBox(height: 16),
                if (orders.isNotEmpty) ...[
                  _summary(orders.length, spent),
                  const SizedBox(height: 16),
                ],
                if (orders.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: _Notice(
                      icon: Icons.receipt_long_outlined,
                      text: l10n.noOrders,
                    ),
                  )
                else
                  for (final o in orders) _OrderCard(order: o),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _summary(int count, num spent) {
    final p = context.palette;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: appCard(context, radius: 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.orders,
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 34,
            color: p.border.withValues(alpha: 0.4),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  ProjectsRepository.egp(spent),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: p.gold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.totalSpent,
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Map<String, dynamic> order;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _date(dynamic ts) {
    if (ts is! Timestamp) return 'Just now';
    final d = ts.toDate();
    return '${_months[d.month - 1]} ${d.day}, ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = AppLocalizations.of(context)!;
    String s(String k) => (order[k] ?? '').toString().trim();
    final status = s('status');
    final price = order['price'] is num ? order['price'] as num : 0;

    final (Color color, String label, String hint) = switch (status) {
      'delivered' => (
        p.accent,
        l10n.delivered,
        'The creator delivered your project. Waiting for admin confirmation.',
      ),
      'completed' => (
        p.success,
        l10n.completed,
        'Order completed. Enjoy your project!',
      ),
      _ => (
        p.gold,
        l10n.paid,
        'Payment is held in escrow until the creator delivers.',
      ),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: appCard(context, radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s('projectTitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.4)),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'By ${s('creatorName').isEmpty ? l10n.creator : s('creatorName')} · ${_date(order['createdAt'])}',
            style: TextStyle(fontSize: 12.5, color: p.muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(l10n.paid, style: TextStyle(color: p.muted)),
              const Spacer(),
              Text(
                ProjectsRepository.egp(price),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: p.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            hint,
            style: TextStyle(fontSize: 12.5, height: 1.4, color: p.muted),
          ),
          if (s('deliveryLink').isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
              decoration: BoxDecoration(
                color: p.bg.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.link_rounded, size: 18, color: p.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s('deliveryLink'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.copyDeliveryLink,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    color: p.accent,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: s('deliveryLink')));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.deliveryLinkCopied)),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.receipt_long_outlined, size: 14, color: p.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  s('transactionId'),
                  style: TextStyle(fontSize: 11.5, color: p.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: p.muted),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted),
            ),
          ],
        ),
      ),
    );
  }
}
