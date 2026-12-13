import 'package:flutter/material.dart';

import '../clothing_order.dart';
import '../customer_profile.dart';
import 'orders_empty_state.dart';

class TailorCustomersList extends StatelessWidget {
  const TailorCustomersList({
    super.key,
    required this.customers,
    required this.orders,
    required this.isLoading,
    required this.isAuthorized,
    required this.onRefresh,
    required this.onCustomerSelected,
    this.errorMessage,
    this.leading,
  });

  final List<CustomerProfile>? customers;
  final List<ClothingOrder> orders;
  final bool isLoading;
  final bool isAuthorized;
  final String? errorMessage;
  final Widget? leading;
  final Future<void> Function() onRefresh;
  final ValueChanged<CustomerProfile> onCustomerSelected;

  @override
  Widget build(BuildContext context) {
    final showState =
        isLoading ||
        !isAuthorized ||
        errorMessage != null ||
        customers == null ||
        customers!.isEmpty;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            itemCount:
                (leading == null ? 0 : 1) + (showState ? 1 : customers!.length),
            itemBuilder: (context, index) {
              if (leading != null && index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: leading,
                );
              }
              if (isLoading) {
                return const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (!isAuthorized) {
                return const OrdersEmptyState(
                  icon: Icons.lock_outline,
                  title: 'الحساب مش حساب خياط',
                  message: 'ادخل بحساب الخياط عشان تشوف العملاء.',
                );
              }
              if (errorMessage != null || customers == null) {
                return OrdersEmptyState(
                  icon: Icons.wifi_off_outlined,
                  title: 'تعذّر تحميل العملاء',
                  message: errorMessage ?? 'اتأكد من الإنترنت واضغط تحديث.',
                  actionLabel: 'حاول تاني',
                  onAction: onRefresh,
                );
              }
              if (customers!.isEmpty) {
                return const OrdersEmptyState(
                  icon: Icons.people_outline,
                  title: 'مفيش عملاء دلوقتي',
                  message: 'العملاء اللي يفتحوا فتلة هيظهروا هنا.',
                );
              }
              final customer = customers![index - (leading == null ? 0 : 1)];
              final orderCount = orders
                  .where(
                    (order) => order.customerNumber == customer.customerNumber,
                  )
                  .length;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(customer.displayName),
                  subtitle: Text(
                    'رقم ${customer.customerNumber} · $orderCount طلبات',
                  ),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => onCustomerSelected(customer),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
