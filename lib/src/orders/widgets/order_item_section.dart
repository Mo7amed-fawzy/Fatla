import 'package:flutter/material.dart';

import '../clothing_item.dart';
import '../clothing_order.dart';
import '../order_repository.dart';
import 'order_photos_sheet.dart';

class OrderItemSection extends StatelessWidget {
  const OrderItemSection({
    super.key,
    required this.order,
    required this.item,
    required this.index,
    this.orderRepository,
  });

  final ClothingOrder order;
  final ClothingItem item;
  final int index;
  final OrderRepository? orderRepository;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'قطعة ${index + 1}: ${item.name}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (item.details.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(item.details, style: const TextStyle(height: 1.5)),
          ],
          if (item.imagePaths.isNotEmpty) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) => FractionallySizedBox(
                  heightFactor: 0.82,
                  child: OrderPhotosSheet(
                    order: order,
                    photoPaths: item.imagePaths,
                    title: item.name,
                    orderRepository: orderRepository,
                  ),
                ),
              ),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('شوف الصورة'),
            ),
          ],
        ],
      ),
    );
  }
}
