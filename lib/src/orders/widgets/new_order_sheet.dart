import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../order_input.dart';
import '../order_photo_compressor.dart';
import '../order_repository.dart';
import 'clothing_item_form.dart';

class NewOrderSheet extends StatefulWidget {
  const NewOrderSheet({super.key, required this.onSubmit});

  final Future<void> Function(OrderInput) onSubmit;

  @override
  State<NewOrderSheet> createState() => _NewOrderSheetState();
}

class _NewOrderSheetState extends State<NewOrderSheet> {
  final _formKey = GlobalKey<FormState>();
  final _input = OrderInput();
  bool _busy = false;
  bool _picking = false;
  String? _error;

  Future<void> _pickPhoto(ClothingItemInput item) async {
    setState(() => _picking = true);
    try {
      final selected = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
      );
      if (selected != null && mounted) {
        setState(() {
          item.selectPhoto(selected);
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'ما قدرناش نفتح الصور. جرّب تاني.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _error = 'راجع نوع القطعة والتعديل المطلوب لكل قطعة.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_input);
      if (mounted) Navigator.of(context).pop(true);
    } on OrderPhotoException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on OrderLimitException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'ما قدرناش نحفظ الطلب. جرّب تاني.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableHeight =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: availableHeight * 0.92,
        child: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'طلب جديد',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ضيف تعديلات القطع في طلب واحد (${_input.items.length}/30).',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          for (
                            var index = 0;
                            index < _input.items.length;
                            index++
                          )
                            ClothingItemForm(
                              key: ValueKey(_input.items[index].id),
                              input: _input.items[index],
                              index: index,
                              onPickPhoto: () =>
                                  _pickPhoto(_input.items[index]),
                              onRemovePhoto: () => setState(
                                () => _input.items[index].removePhoto(),
                              ),
                              onRemove: _input.items.length == 1
                                  ? null
                                  : () => setState(
                                      () => _input.removeItem(
                                        _input.items[index],
                                      ),
                                    ),
                            ),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _busy || _input.items.length >= 30
                                  ? null
                                  : () => setState(_input.addItem),
                              icon: const Icon(Icons.add),
                              label: const Text('ضيف قطعة تانية'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _busy || _picking ? null : _submit,
                    child: Text(_busy ? 'لحظة...' : 'احفظ الطلب'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
