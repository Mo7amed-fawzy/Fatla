import 'package:flutter/material.dart';

import '../../theme.dart';

const orderStatuses = {
  'pending': 'قيد الاستلام',
  'in_progress': 'جاري الشغل',
  'ready': 'جاهز للاستلام',
  'delivered': 'اتسلّم',
};

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (color, icon) = switch (status) {
      'pending' => (
        dark ? const Color(0xFFF2C477) : FatlaColors.pending,
        Icons.schedule_outlined,
      ),
      'in_progress' => (
        dark ? const Color(0xFFF2B36B) : FatlaColors.progress,
        Icons.handyman_outlined,
      ),
      'ready' => (
        dark ? const Color(0xFF9EDAB8) : FatlaColors.ready,
        Icons.check_circle_outline,
      ),
      'delivered' => (
        dark ? const Color(0xFFB7C8DE) : FatlaColors.delivered,
        Icons.inventory_2_outlined,
      ),
      _ => (
        dark ? const Color(0xFFB7C8DE) : FatlaColors.delivered,
        Icons.info_outline,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 6),
          Text(
            orderStatuses[status] ?? status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
