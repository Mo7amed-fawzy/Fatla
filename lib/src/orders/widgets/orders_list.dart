import 'package:flutter/material.dart';

import '../clothing_order.dart';
import '../clothing_item.dart';
import '../order_repository.dart';
import 'order_card.dart';
import 'orders_dashboard_header.dart';
import 'orders_empty_state.dart';

class OrdersList extends StatelessWidget {
  const OrdersList({
    super.key,
    required this.orders,
    required this.isTailor,
    required this.isLoading,
    required this.onRefresh,
    this.isAuthorized = true,
    this.errorMessage,
    this.onAddOrder,
    this.onStatusChanged,
    this.onItemCompletionChanged,
    this.onClose,
    this.onDeleteArchive,
    this.onDeleteForEveryone,
    this.registeredCustomers,
    this.orderRepository,
    this.showHeader = true,
    this.leading,
    this.emptyTitle,
    this.emptyMessage,
  });

  final List<ClothingOrder> orders;
  final bool isTailor;
  final bool isLoading;
  final bool isAuthorized;
  final String? errorMessage;
  final Future<void> Function() onRefresh;
  final VoidCallback? onAddOrder;
  final void Function(ClothingOrder, String)? onStatusChanged;
  final Future<void> Function(ClothingOrder, ClothingItem, bool)?
  onItemCompletionChanged;
  final void Function(ClothingOrder)? onClose;
  final void Function(ClothingOrder)? onDeleteArchive;
  final void Function(ClothingOrder)? onDeleteForEveryone;
  final int? registeredCustomers;
  final OrderRepository? orderRepository;
  final bool showHeader;
  final Widget? leading;
  final String? emptyTitle;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    final showState =
        isLoading || errorMessage != null || !isAuthorized || orders.isEmpty;
    final ready = orders.where((order) => order.status == 'ready').length;
    final prefixCount = (showHeader ? 1 : 0) + (leading == null ? 0 : 1);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            itemCount: prefixCount + (showState ? 1 : orders.length),
            itemBuilder: (context, index) {
              if (leading != null && index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: leading,
                );
              }
              if (showHeader && index == (leading == null ? 0 : 1)) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: OrdersDashboardHeader(
                    isTailor: isTailor,
                    total: orders.length,
                    ready: ready,
                    registeredCustomers: registeredCustomers,
                  ),
                );
              }
              if (isLoading) {
                return const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (errorMessage != null) {
                return OrdersEmptyState(
                  icon: Icons.wifi_off_outlined,
                  title: 'تعذّر تحميل الطلبات',
                  message: errorMessage!,
                  actionLabel: 'حاول تاني',
                  onAction: onRefresh,
                );
              }
              if (!isAuthorized) {
                return const OrdersEmptyState(
                  icon: Icons.lock_outline,
                  title: 'الحساب مش حساب خياط',
                  message:
                      'ادخل بحساب الخياط المخصص عشان تقدر تشوف طلبات العملاء.',
                );
              }
              if (orders.isEmpty) {
                return OrdersEmptyState(
                  icon: Icons.checkroom_outlined,
                  title:
                      emptyTitle ??
                      (isTailor ? 'مفيش طلبات دلوقتي' : 'لسه ما ضفتش هدوم'),
                  message:
                      emptyMessage ??
                      (isTailor
                          ? 'أول ما عميل يضيف قطعة هتظهر هنا.'
                          : 'ضيف أول قطعة، وبعدها تابع حالتها من هنا.'),
                  actionLabel: isTailor ? 'تحديث' : 'ضيف هدوم',
                  onAction: isTailor ? onRefresh : onAddOrder,
                );
              }
              final order = orders[index - prefixCount];
              return OrderCard(
                order: order,
                orderRepository: orderRepository,
                showCustomer: isTailor,
                onStatusChanged:
                    onStatusChanged == null || order.isRemoteDeleted
                    ? null
                    : (status) => onStatusChanged!(order, status),
                onItemCompletionChanged: onItemCompletionChanged == null
                    ? null
                    : (item, completed) =>
                          onItemCompletionChanged!(order, item, completed),
                onClose:
                    onClose != null &&
                        order.status == 'delivered' &&
                        order.tailorArchivedAt != null
                    ? () => onClose!(order)
                    : null,
                onDeleteArchive:
                    onDeleteArchive != null && order.isRemoteDeleted
                    ? () => onDeleteArchive!(order)
                    : null,
                onDeleteForEveryone:
                    onDeleteForEveryone != null &&
                        !order.isRemoteDeleted &&
                        order.status == 'delivered' &&
                        order.tailorArchivedAt != null
                    ? () => onDeleteForEveryone!(order)
                    : null,
              );
            },
          ),
        ),
      ),
    );
  }
}
