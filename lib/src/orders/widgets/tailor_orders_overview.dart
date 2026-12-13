import 'package:flutter/material.dart';

import '../customer_profile.dart';
import '../orders_section.dart';
import 'orders_dashboard_header.dart';

class TailorOrdersOverview extends StatelessWidget {
  const TailorOrdersOverview({
    super.key,
    required this.total,
    required this.ready,
    required this.registeredCustomers,
    required this.selectedSection,
    required this.onSectionSelected,
    required this.selectedCustomer,
    required this.onCustomerClosed,
  });

  final int total;
  final int ready;
  final int? registeredCustomers;
  final OrdersSection selectedSection;
  final ValueChanged<OrdersSection> onSectionSelected;
  final CustomerProfile? selectedCustomer;
  final VoidCallback onCustomerClosed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        OrdersDashboardHeader(
          isTailor: true,
          total: total,
          ready: ready,
          registeredCustomers: registeredCustomers,
          selectedSection: selectedSection,
          onSectionSelected: onSectionSelected,
        ),
        if (selectedCustomer != null) ...[
          const SizedBox(height: 8),
          ListTile(
            title: Text('طلبات ${selectedCustomer!.displayName}'),
            subtitle: Text('رقم ${selectedCustomer!.customerNumber}'),
            trailing: IconButton(
              tooltip: 'الرجوع للعملاء',
              onPressed: onCustomerClosed,
              icon: const Icon(Icons.arrow_back),
            ),
          ),
        ],
      ],
    );
  }
}
