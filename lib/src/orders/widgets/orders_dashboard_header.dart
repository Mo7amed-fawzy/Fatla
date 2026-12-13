import 'package:flutter/material.dart';

import '../../theme.dart';
import '../orders_section.dart';
import 'orders_header_metric.dart';

class OrdersDashboardHeader extends StatelessWidget {
  const OrdersDashboardHeader({
    super.key,
    required this.isTailor,
    required this.total,
    required this.ready,
    this.registeredCustomers,
    this.selectedSection = OrdersSection.all,
    this.onSectionSelected,
  });

  final bool isTailor;
  final int total;
  final int ready;
  final int? registeredCustomers;
  final OrdersSection selectedSection;
  final ValueChanged<OrdersSection>? onSectionSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF713619)
            : FatlaColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.checkroom_outlined,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isTailor ? 'ورشة فتلة' : 'هدومك مع فتلة',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            isTailor
                ? 'كل طلبات العملاء في مكان واحد'
                : 'تابع شغل الخياط خطوة بخطوة',
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OrdersHeaderMetric(
                label: 'كل الطلبات',
                value: total,
                isSelected: isTailor && selectedSection == OrdersSection.all,
                onTap: onSectionSelected == null
                    ? null
                    : () => onSectionSelected!(OrdersSection.all),
              ),
              if (registeredCustomers != null)
                OrdersHeaderMetric(
                  label: 'العملاء',
                  value: registeredCustomers!,
                  isSelected: selectedSection == OrdersSection.customers,
                  onTap: onSectionSelected == null
                      ? null
                      : () => onSectionSelected!(OrdersSection.customers),
                ),
              OrdersHeaderMetric(
                label: 'جاهز للاستلام',
                value: ready,
                isSelected: isTailor && selectedSection == OrdersSection.ready,
                onTap: onSectionSelected == null
                    ? null
                    : () => onSectionSelected!(OrdersSection.ready),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
