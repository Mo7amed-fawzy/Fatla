import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../updates/widgets/app_update_button.dart';
import 'clothing_order.dart';
import 'customer_profile.dart';
import 'order_repository.dart';
import 'orders_section.dart';
import 'widgets/orders_dashboard_header.dart';
import 'widgets/orders_list.dart';
import 'widgets/tailor_customers_list.dart';

class TailorOrdersScreen extends StatefulWidget {
  const TailorOrdersScreen({
    super.key,
    required this.client,
    required this.onExit,
  });

  final SupabaseClient client;
  final VoidCallback onExit;

  @override
  State<TailorOrdersScreen> createState() => _TailorOrdersScreenState();
}

class _TailorOrdersScreenState extends State<TailorOrdersScreen> {
  late final _repository = OrderRepository(client: widget.client);
  List<ClothingOrder> _orders = [];
  List<CustomerProfile>? _customers;
  int? _registeredCustomers;
  OrdersSection _selectedSection = OrdersSection.all;
  CustomerProfile? _selectedCustomer;
  bool _loading = true;
  bool _loadingCustomers = false;
  bool _authorized = false;
  String? _error;
  String? _customersError;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    try {
      final orders = await _repository.cachedOrders();
      final customerCount = await _repository.cachedCustomerCount();
      final hasSnapshot = await _repository.hasTailorSnapshot();
      if (mounted) {
        setState(() {
          _authorized = hasSnapshot;
          _orders = orders;
          _registeredCustomers = customerCount;
          _loading = false;
        });
      }
      final authorized = await _repository.isTailor();
      if (mounted) setState(() => _authorized = authorized);
      if (!authorized) return;
      if (!hasSnapshot) {
        await _refresh(checkRole: false);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          if (_orders.isEmpty) {
            _error = 'ما قدرناش نفتح الأرشيف. حاول تاني.';
          }
        });
      }
    }
  }

  Future<void> _refresh({bool checkRole = true}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final authorized = !checkRole || await _repository.isTailor();
      if (!authorized) {
        if (mounted) setState(() => _authorized = false);
        return;
      }
      final ordersFuture = _repository.refreshTailorOrders();
      final countFuture = _repository.registeredCustomerCount();
      final orders = await ordersFuture;
      final customerCount = await countFuture;
      if (mounted) {
        setState(() {
          _authorized = true;
          _orders = orders;
          _registeredCustomers = customerCount;
        });
      }
      if (_customers != null) await _loadCustomers();
    } catch (_) {
      if (mounted) {
        setState(() {
          if (_orders.isEmpty) {
            _error = 'اتأكد من الإنترنت واضغط تحديث.';
          }
        });
        if (_orders.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('التحديث فشل. الأرشيف المحلي لسه ظاهر.'),
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadCustomers() async {
    if (!mounted || !_authorized || _loadingCustomers) return;
    setState(() {
      _loadingCustomers = true;
      _customersError = null;
    });
    try {
      final customers = await _repository.customerProfiles();
      if (mounted) {
        setState(() {
          _customers = customers;
          _registeredCustomers = customers.length;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _customersError = 'اتأكد من الإنترنت واضغط تحديث.');
      }
    } finally {
      if (mounted) setState(() => _loadingCustomers = false);
    }
  }

  void _selectSection(OrdersSection section) {
    setState(() {
      _selectedSection = section;
      _selectedCustomer = null;
    });
    if (section == OrdersSection.customers && _customers == null) {
      _loadCustomers();
    }
  }

  Future<void> _changeStatus(ClothingOrder order, String status) async {
    try {
      final updated = await _repository.updateStatus(order, status);
      if (mounted) {
        setState(() {
          _orders = _orders
              .map((current) => current.id == order.id ? updated : current)
              .toList();
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ما قدرناش نغيّر الحالة.')),
        );
      }
    }
  }

  Future<void> _deleteLocalArchive(ClothingOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف من الأرشيف المحلي؟'),
        content: const Text('هيتم حذف الطلب وصوره من فتلة على الجهاز ده فقط.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _repository.deleteLocalArchive(order);
      final orders = await _repository.cachedOrders();
      if (mounted) setState(() => _orders = orders);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ما قدرناش نمسح الطلب من الأرشيف.')),
        );
      }
    }
  }

  Future<void> _deleteForEveryone(ClothingOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الطلب من عند الكل؟'),
        content: const Text(
          'هيتم حذف الطلب وصوره نهائيًا من عند العميل ومن أرشيف الخياط. ما ينفعش ترجعهم بعد الحذف.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف نهائي'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _repository.deleteDeliveredOrder(order);
      final orders = await _repository.cachedOrders();
      if (mounted) setState(() => _orders = orders);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ما قدرناش نحذف الطلب من عند الكل.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final readyCount = _orders.where((order) => order.status == 'ready').length;
    final visibleOrders = switch (_selectedSection) {
      OrdersSection.all => _orders,
      OrdersSection.ready =>
        _orders.where((order) => order.status == 'ready').toList(),
      OrdersSection.customers =>
        _selectedCustomer == null
            ? <ClothingOrder>[]
            : _orders
                  .where(
                    (order) =>
                        order.customerNumber ==
                        _selectedCustomer!.customerNumber,
                  )
                  .toList(),
    };
    return Scaffold(
      appBar: AppBar(
        title: const Text('طلبات العملاء'),
        actions: [
          const AppUpdateButton(),
          IconButton(
            tooltip: 'تحديث الطلبات',
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'خروج الخياط',
            onPressed: widget.onExit,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: OrdersDashboardHeader(
                  isTailor: true,
                  total: _orders.length,
                  ready: readyCount,
                  registeredCustomers: _registeredCustomers,
                  selectedSection: _selectedSection,
                  onSectionSelected: _selectSection,
                ),
              ),
            ),
          ),
          if (_selectedCustomer != null)
            ListTile(
              title: Text('طلبات ${_selectedCustomer!.displayName}'),
              subtitle: Text('رقم ${_selectedCustomer!.customerNumber}'),
              trailing: IconButton(
                tooltip: 'الرجوع للعملاء',
                onPressed: () => setState(() => _selectedCustomer = null),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
          Expanded(
            child:
                _selectedSection == OrdersSection.customers &&
                    _selectedCustomer == null
                ? TailorCustomersList(
                    customers: _customers,
                    orders: _orders,
                    isLoading: _loadingCustomers,
                    isAuthorized: _authorized,
                    errorMessage: _customersError,
                    onRefresh: _loadCustomers,
                    onCustomerSelected: (customer) =>
                        setState(() => _selectedCustomer = customer),
                  )
                : OrdersList(
                    orders: visibleOrders,
                    isTailor: true,
                    isLoading: _loading,
                    isAuthorized: _authorized,
                    errorMessage: _error,
                    showHeader: false,
                    emptyTitle: _selectedSection == OrdersSection.ready
                        ? 'مفيش طلبات جاهزة دلوقتي'
                        : _selectedSection == OrdersSection.customers
                        ? 'العميل ده ملوش طلبات دلوقتي'
                        : null,
                    emptyMessage: _selectedSection == OrdersSection.ready
                        ? 'الطلبات الجاهزة للاستلام هتظهر هنا.'
                        : null,
                    onRefresh: _refresh,
                    onStatusChanged: _changeStatus,
                    onDeleteArchive: _deleteLocalArchive,
                    onDeleteForEveryone: _deleteForEveryone,
                    orderRepository: _repository,
                  ),
          ),
        ],
      ),
    );
  }
}
