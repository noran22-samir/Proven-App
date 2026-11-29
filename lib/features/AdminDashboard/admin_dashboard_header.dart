import 'package:flutter/material.dart';
import 'package:proven/core/theme/app_palette.dart';

class AdminDashboardHeader extends StatelessWidget {
  const AdminDashboardHeader({super.key, required this.onLogout});

  final VoidCallback onLogout;

  Future<void> _confirm(BuildContext context) async {
    final p = context.palette;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.card,
        title: Text(
          'Log out?',
          style: TextStyle(color: p.text),
        ),
        content: Text(
          'You will need to sign in again.',
          style: TextStyle(color: p.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: p.accent)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Log out',
              style: TextStyle(color: Color(0xFFFF8A80)),
            ),
          ),
        ],
      ),
    );

    if (ok == true) onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.shield_rounded,
                    size: 14,
                    color: p.accent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'ADMINISTRATIVE',
                    style: TextStyle(
                      color: p.accent.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w800,
                      fontSize: 10.5,
                      letterSpacing: 1.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Admin Dashboard',
                style: TextStyle(
                  color: p.text,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Review projects and track orders',
                style: TextStyle(
                  color: p.muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Tooltip(
          message: 'Log out',
          child: InkWell(
            onTap: () => _confirm(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: p.card.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: p.border.withValues(alpha: 0.25),
                ),
              ),
              child: Icon(
                Icons.logout_rounded,
                size: 20,
                color: p.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
