import 'package:flutter/material.dart';

class EditCustomerNameSheet extends StatefulWidget {
  const EditCustomerNameSheet({super.key, required this.currentName});

  final String currentName;

  @override
  State<EditCustomerNameSheet> createState() => _EditCustomerNameSheetState();
}

class _EditCustomerNameSheetState extends State<EditCustomerNameSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _name = widget.currentName;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_name.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'تغيير الاسم',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: widget.currentName,
                autofocus: true,
                maxLength: 120,
                decoration: const InputDecoration(labelText: 'اسمك عند الخياط'),
                textInputAction: TextInputAction.done,
                onChanged: (value) => _name = value,
                onFieldSubmitted: (_) => _save(),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'اكتب اسمك' : null,
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _save, child: const Text('حفظ الاسم')),
            ],
          ),
        ),
      ),
    );
  }
}
