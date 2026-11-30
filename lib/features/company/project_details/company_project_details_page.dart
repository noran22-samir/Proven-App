import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:proven/core/theme/app_palette.dart';
import 'package:proven/core/theme/app_ui.dart';
import 'package:proven/core/theme/colors.dart';
import 'package:proven/features/company/checkout/checkout_page.dart';
import 'package:proven/features/orders/orders_repository.dart';
import 'package:proven/features/projects/projects_repository.dart';
import 'package:proven/l10n/app_localizations.dart';

class _Loaded {
  const _Loaded(this.project, this.purchased);
  final Map<String, dynamic>? project;
  final bool purchased;
}

class CompanyProjectDetailsPage extends StatefulWidget {
  const CompanyProjectDetailsPage({
    super.key,
    required this.projectId,
    this.onViewOrders,
  });

  final String projectId;

  final VoidCallback? onViewOrders;

  @override
  State<CompanyProjectDetailsPage> createState() =>
      _CompanyProjectDetailsPageState();
}

class _CompanyProjectDetailsPageState extends State<CompanyProjectDetailsPage> {
  final _projects = ProjectsRepository();
  final _orders = OrdersRepository();
  late Future<_Loaded> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Loaded> _load() async {
    final p = await _projects.getById(widget.projectId);
    final bought = p == null
        ? false
        : await _orders.hasPurchased(widget.projectId);
    return _Loaded(p, bought);
  }

  void _reload() => setState(() {
    _future = _load();
  });

  Future<void> _buy(
    String title,
    num price,
    String ownerName,
    String imageUrl,
  ) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (checkoutContext) => CheckoutScreen(
          projectTitle: title,
          developerName: ownerName,
          price: price.toInt(),
          imageUrl: imageUrl.startsWith('http') ? imageUrl : null,
          onBack: () => Navigator.of(checkoutContext).pop(),
          onPaid: (transactionId) => _createOrder(),
          onBackToMarketplace: () {
            Navigator.of(checkoutContext).pop();
            if (mounted) Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  Future<String?> _createOrder() async {
    try {
      await _orders.buy(widget.projectId);
      if (mounted) _reload();
      return null;
    } on OrderException catch (e) {
      return switch (e.code) {
        'already-purchased' => 'You already bought this project.',
        'project-unavailable' => 'This project is no longer available.',
        _ => 'Please log in again.',
      };
    } on FirebaseException catch (e) {
      return e.code == 'permission-denied'
          ? 'Only company accounts can buy projects.'
          : 'Could not complete the payment. Check your internet.';
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.projectDetails)),
      body: FutureBuilder<_Loaded>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError || snap.data?.project == null) {
            return _Notice(
              icon: Icons.inventory_2_outlined,
              text: snap.hasError
                  ? 'Could not load this project.\nIt may no longer be available.'
                  : 'Project not found.',
              onRetry: _reload,
            );
          }
          return _content(snap.data!.project!, snap.data!.purchased);
        },
      ),
    );
  }

  Widget _content(Map<String, dynamic> proj, bool purchased) {
    final pal = context.palette;
    final l10n = AppLocalizations.of(context)!;
    String s(String k) => (proj[k] ?? '').toString().trim();
    final price = proj['price'] is num ? proj['price'] as num : 0;
    final images = proj['images'] is List ? proj['images'] as List : const [];
    final tech = proj['techStack'] is List
        ? (proj['techStack'] as List).map((e) => '$e').toList()
        : <String>[];
    final title = s('title');

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _cover(images.isEmpty ? '' : '${images.first}'),
              const SizedBox(height: 16),
              Row(
                children: [
                  _Chip(s('category'), pal.accent),
                  const SizedBox(width: 8),
                  _Chip(
                    'Admin verified',
                    pal.success,
                    icon: Icons.verified_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 16,
                    color: pal.muted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'By ${s('ownerName').isEmpty ? 'Creator' : s('ownerName')}',
                    style: TextStyle(color: pal.muted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Box(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PRICE',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 1,
                              color: pal.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ProjectsRepository.egp(price),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: pal.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 44,
                      color: pal.border.withValues(alpha: 0.4),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _license(s('licenseType')),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: pal.accent,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Escrow protected payment',
                            style: TextStyle(fontSize: 12, color: pal.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Box(
                title: l10n.description,
                child: Text(
                  s('description').isEmpty ? '—' : s('description'),
                  style: TextStyle(
                    height: 1.55,
                    color: pal.text.withValues(alpha: 0.88),
                  ),
                ),
              ),
              if (tech.isNotEmpty) ...[
                const SizedBox(height: 12),
                _Box(
                  title: l10n.techStack,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final t in tech) _Chip(t, pal.accent)],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _Box(
                title: l10n.links,
                child: Column(
                  children: [
                    _LinkRow(
                      icon: Icons.play_circle_outline_rounded,
                      label: l10n.liveDemo,
                      url: s('demoLink'),
                      emptyText: 'No demo link',
                    ),
                    const Divider(height: 20),
                    _LinkRow(
                      icon: Icons.code_rounded,
                      label: l10n.sourceCode,
                      url: purchased ? s('githubLink') : '',
                      emptyText: purchased
                          ? 'No source link'
                          : 'Unlocked after purchase',
                      locked: !purchased,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _buyBar(
          title,
          price,
          purchased,
          s('ownerName').isEmpty ? 'Creator' : s('ownerName'),
          images.isEmpty ? '' : '${images.first}',
        ),
      ],
    );
  }

  Widget _buyBar(
    String title,
    num price,
    bool purchased,
    String ownerName,
    String imageUrl,
  ) {
    final pal = context.palette;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: pal.bg,
        border: Border(
          top: BorderSide(color: pal.border.withValues(alpha: 0.4)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: purchased
              ? OutlinedButton.icon(
                  onPressed: widget.onViewOrders == null
                      ? null
                      : () {
                          Navigator.pop(context);
                          widget.onViewOrders!();
                        },
                  icon: Icon(Icons.check_circle_rounded, color: pal.success),
                  label: Text(l10n.purchasedViewOrders),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: pal.success,
                    side: BorderSide(color: pal.success.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                )
              : FilledButton.icon(
                  onPressed: () => _buy(title, price, ownerName, imageUrl),
                  icon: const Icon(Icons.lock_outline_rounded, size: 20),
                  label: Text(
                    'Buy now · ${ProjectsRepository.egp(price)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brandNavy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _cover(String url) {
    final pal = context.palette;
    Widget placeholder() => Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [pal.headerStart, pal.headerEnd]),
      ),
      child: Center(
        child: Icon(Icons.lock_outline_rounded, size: 44, color: pal.accent),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 190,
        width: double.infinity,
        child: url.startsWith('http')
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => placeholder(),
              )
            : placeholder(),
      ),
    );
  }

  static String _license(String raw) {
    switch (raw) {
      case 'turnkey':
        return 'Turnkey license';
      case 'source':
        return 'Includes source code';
      case 'enterprise':
        return 'Enterprise ready';
      default:
        return raw.isEmpty ? 'Standard license' : raw;
    }
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.child, this.title});
  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: appCard(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.color, {this.icon});
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.label,
    required this.url,
    required this.emptyText,
    this.locked = false,
  });

  final IconData icon;
  final String label;
  final String url;
  final String emptyText;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final has = url.isNotEmpty;
    return Row(
      children: [
        Icon(
          locked ? Icons.lock_outline_rounded : icon,
          size: 20,
          color: pal.accent,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12.5, color: pal.muted)),
              const SizedBox(height: 2),
              Text(
                has ? url : emptyText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  color: has ? pal.text : pal.muted.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
        if (has)
          IconButton(
            tooltip: 'Copy link',
            icon: const Icon(Icons.copy_rounded, size: 18),
            color: pal.accent,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: url));
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Link copied')));
            },
          ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.text,
    required this.onRetry,
  });
  final IconData icon;
  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: pal.muted),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: pal.muted),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
