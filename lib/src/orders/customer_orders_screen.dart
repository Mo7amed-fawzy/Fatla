import 'package:flutter/material.dart';

import '../auth/tailor_portal.dart';
import '../updates/widgets/app_update_button.dart';
import 'clothing_order.dart';
import 'customer_profile.dart';
import 'customer_settings_screen.dart';
import 'order_repository.dart';
import 'widgets/new_order_sheet.dart';
import 'widgets/orders_list.dart';
import 'widgets/tailor_entry_title.dart';

class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({super.key});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  final _repository = const OrderRepository();
  List<ClothingOrder> _orders = [];
  CustomerProfile? _profile;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    try {
      final profile = await _repository.cachedProfile();
      final orders = await _repository.cachedOrders();
      if (mounted) {
        setState(() {
          _profile = profile;
          _orders = orders;
          _loading = false;
        });
      }
      if (profile == null || !await _repository.hasCustomerSnapshot()) {
        await _refresh();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'ما قدرناش نفتح طلباتك. حاول تاني.';
        });
      }
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = _profile ?? await _repository.getOrCreateProfile();
      final orders = await _repository.refreshCustomerOrders();
      if (mounted) {
        setState(() {
          _profile = profile;
          _orders = orders;
        });
      }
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
              content: Text('التحديث فشل. طلباتك المحفوظة لسه ظاهرة.'),
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addOrder() async {
    final profile = _profile;
    if (profile == null || _orders.isNotEmpty) return;
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => NewOrderSheet(
        onSubmit: (input) async {
          await _repository.addOrder(input, profile);
        },
      ),
    );
    if (added == true) {
      final orders = await _repository.cachedOrders();
      if (mounted) setState(() => _orders = orders);
    }
  }

  Future<void> _closeOrder(ClothingOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إغلاق الطلب؟'),
        content: const Text(
          'هيتم حذف الطلب وصوره من Supabase. الخياط هيحتفظ بنسخته في أرشيف التطبيق.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('إغلاق الطلب'),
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
          const SnackBar(content: Text('ما قدرناش نقفل الطلب. حاول تاني.')),
        );
      }
    }
  }

  Future<CustomerProfile> _updateName(String name) async {
    final profile = await _repository.updateCustomerName(name);
    if (mounted) setState(() => _profile = profile);
    return profile;
  }

  void _openSettings() {
    final profile = _profile;
    if (profile == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => CustomerSettingsScreen(
          profile: profile,
          onNameChanged: _updateName,
        ),
      ),
    );
  }

  void _openTailorPortal() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (context) => const TailorPortal()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TailorEntryTitle(onOpen: _openTailorPortal),
        actions: [
          const AppUpdateButton(),
          IconButton(
            tooltip: 'تحديث الطلبات',
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'إعداداتي',
            onPressed: _profile == null ? null : _openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: _orders.isEmpty
          ? FloatingActionButton.extended(
              onPressed: _profile == null || _loading ? null : _addOrder,
              icon: const Icon(Icons.add),
              label: const Text('ضيف طلب'),
            )
          : null,
      body: OrdersList(
        orders: _orders,
        isTailor: false,
        isLoading: _loading,
        errorMessage: _error,
        onRefresh: _refresh,
        onAddOrder: _orders.isEmpty ? _addOrder : null,
        onClose: _closeOrder,
      ),
    );
  }
}
