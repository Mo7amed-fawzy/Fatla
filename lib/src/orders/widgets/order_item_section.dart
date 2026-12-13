import 'package:flutter/material.dart';

import '../clothing_item.dart';
import '../clothing_order.dart';
import '../order_repository.dart';
import 'order_photos_sheet.dart';

class OrderItemSection extends StatefulWidget {
  const OrderItemSection({
    super.key,
    required this.order,
    required this.item,
    required this.index,
    this.orderRepository,
    this.onCompletionChanged,
  });

  final ClothingOrder order;
  final ClothingItem item;
  final int index;
  final OrderRepository? orderRepository;
  final Future<void> Function(bool)? onCompletionChanged;

  @override
  State<OrderItemSection> createState() => _OrderItemSectionState();
}

class _OrderItemSectionState extends State<OrderItemSection> {
  bool _saving = false;

  Future<void> _toggleCompleted() async {
    final onCompletionChanged = widget.onCompletionChanged;
    if (_saving || onCompletionChanged == null) return;
    setState(() => _saving = true);
    try {
      await onCompletionChanged(
        !widget.order.completedItemIds.contains(widget.item.id),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showPhotos() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.82,
        child: OrderPhotosSheet(
          order: widget.order,
          photoPaths: widget.item.imagePaths,
          title: widget.item.name,
          orderRepository: widget.orderRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final completed = widget.order.completedItemIds.contains(widget.item.id);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AnimatedContainer(
        duration: MediaQuery.of(context).disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: completed
              ? colors.tertiary.withValues(alpha: 0.08)
              : colors.surfaceContainerLow,
          border: Border.all(
            color: completed
                ? colors.tertiary.withValues(alpha: 0.55)
                : colors.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: completed
                          ? colors.tertiary.withValues(alpha: 0.14)
                          : colors.primaryContainer,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      '${widget.index + 1}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: completed ? colors.tertiary : colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.item.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (widget.item.details.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            widget.item.details,
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(height: 1.5),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (completed) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.check_circle, color: colors.tertiary, size: 24),
                  ],
                ],
              ),
              if (widget.item.imagePaths.isNotEmpty) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _showPhotos,
                    style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('عرض الصورة'),
                  ),
                ),
              ],
              if (widget.onCompletionChanged != null) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _saving ? null : _toggleCompleted,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: completed
                        ? colors.tertiary
                        : colors.primaryContainer,
                    foregroundColor: completed
                        ? colors.onTertiary
                        : colors.onPrimaryContainer,
                  ),
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          completed
                              ? Icons.check_circle
                              : Icons.check_circle_outline,
                        ),
                  label: Text(
                    _saving
                        ? 'جارٍ الحفظ...'
                        : completed
                        ? 'تم الإنجاز · اضغط للتراجع'
                        : 'تحديد كمكتملة',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
