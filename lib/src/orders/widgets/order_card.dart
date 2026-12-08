import 'package:flutter/material.dart';

import '../../theme.dart';
import '../clothing_order.dart';
import '../order_repository.dart';
import 'order_item_section.dart';
import 'order_status_badge.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    this.showCustomer = false,
    this.onStatusChanged,
    this.onClose,
    this.onDeleteArchive,
    this.onDeleteForEveryone,
    this.orderRepository,
  });

  final ClothingOrder order;
  final bool showCustomer;
  final ValueChanged<String>? onStatusChanged;
  final VoidCallback? onClose;
  final VoidCallback? onDeleteArchive;
  final VoidCallback? onDeleteForEveryone;
  final OrderRepository? orderRepository;

  @override
  Widget build(BuildContext context) {
    final date = order.createdAt.toLocal();
    final items = order.displayItems;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: FatlaColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.checkroom_outlined,
                    color: FatlaColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'طلب تعديل · ${items.length} قطعة',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}/${date.month}/${date.year}',
                        style: const TextStyle(
                          color: FatlaColors.mutedText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            OrderStatusBadge(status: order.status),
            if (order.isRemoteDeleted) ...[
              const SizedBox(height: 10),
              const Text('محفوظ في أرشيف الخياط على الجهاز'),
            ],
            if (showCustomer) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 18,
                    color: FatlaColors.mutedText,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.customerNumber == null
                          ? 'العميل: ${order.customerName}'
                          : 'العميل: ${order.customerName} · رقم ${order.customerNumber}',
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            const Divider(height: 1, color: FatlaColors.border),
            if (items.length == 1)
              OrderItemSection(
                order: order,
                item: items.first,
                index: 0,
                orderRepository: orderRepository,
              )
            else
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('التعديلات (${items.length})'),
                children: [
                  for (var index = 0; index < items.length; index++)
                    OrderItemSection(
                      order: order,
                      item: items[index],
                      index: index,
                      orderRepository: orderRepository,
                    ),
                ],
              ),
            if (onStatusChanged != null) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: order.status,
                decoration: const InputDecoration(
                  labelText: 'تغيير حالة الطلب',
                ),
                items: orderStatuses.entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null && value != order.status) {
                    onStatusChanged!(value);
                  }
                },
              ),
            ],
            if (onClose != null) ...[
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                onPressed: onClose,
                icon: const Icon(Icons.inventory_2_outlined),
                label: const Text('إغلاق الطلب'),
              ),
            ],
            if (onDeleteArchive != null) ...[
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed: onDeleteArchive,
                icon: const Icon(Icons.delete_outline),
                label: const Text('حذف من الأرشيف المحلي'),
              ),
            ],
            if (onDeleteForEveryone != null) ...[
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed: onDeleteForEveryone,
                icon: const Icon(Icons.delete_forever_outlined),
                label: const Text('حذف الطلب من عند الكل'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
