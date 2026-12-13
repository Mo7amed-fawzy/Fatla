import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'customer_profile.dart';
import 'widgets/edit_customer_name_sheet.dart';
import 'widgets/theme_selector.dart';

class CustomerSettingsScreen extends StatefulWidget {
  const CustomerSettingsScreen({
    super.key,
    required this.profile,
    required this.onNameChanged,
  });

  final CustomerProfile profile;
  final Future<CustomerProfile> Function(String) onNameChanged;

  @override
  State<CustomerSettingsScreen> createState() => _CustomerSettingsScreenState();
}

class _CustomerSettingsScreenState extends State<CustomerSettingsScreen> {
  late CustomerProfile _profile = widget.profile;
  bool _saving = false;

  Future<void> _editName() async {
    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          EditCustomerNameSheet(currentName: _profile.displayName),
    );
    if (name == null || name == _profile.displayName || !mounted) return;
    setState(() => _saving = true);
    try {
      final profile = await widget.onNameChanged(name);
      if (mounted) {
        setState(() => _profile = profile);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('اتحفظ الاسم.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ما قدرناش نحفظ الاسم. جرّب تاني.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _copyNumber() async {
    await Clipboard.setData(
      ClipboardData(text: _profile.customerNumber.toString()),
    );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('اتنسخ رقم العميل.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعداداتي')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'بياناتك عند الخياط',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'قول اسمك ورقمك للخياط عشان يلاقي طلباتك بسهولة.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'اسمك',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _profile.displayName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _saving ? null : _editName,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('تغيير الاسم'),
                      ),
                      const Divider(height: 32),
                      Text(
                        'رقم العميل',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_profile.customerNumber}',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _copyNumber,
                        icon: const Icon(Icons.copy_outlined),
                        label: const Text('نسخ الرقم'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const ThemeSelector(),
            ],
          ),
        ),
      ),
    );
  }
}
