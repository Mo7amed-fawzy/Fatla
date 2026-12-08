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
    final (color, icon) = switch (status) {
      'pending' => (FatlaColors.pending, Icons.schedule_outlined),
      'in_progress' => (FatlaColors.progress, Icons.handyman_outlined),
      'ready' => (FatlaColors.ready, Icons.check_circle_outline),
      'delivered' => (FatlaColors.delivered, Icons.inventory_2_outlined),
      _ => (FatlaColors.delivered, Icons.info_outline),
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
