import 'dart:io';

import 'package:flutter/material.dart';

import '../order_input.dart';

class ClothingItemForm extends StatelessWidget {
  const ClothingItemForm({
    super.key,
    required this.input,
    required this.index,
    required this.onPickPhoto,
    required this.onRemovePhoto,
    this.onRemove,
  });

  final ClothingItemInput input;
  final int index;
  final VoidCallback onPickPhoto;
  final VoidCallback onRemovePhoto;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'قطعة ${index + 1}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    tooltip: 'احذف القطعة',
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: input.name,
              maxLength: 120,
              decoration: const InputDecoration(
                labelText: 'نوع القطعة',
                hintText: 'مثلاً: بنطلون أو جاكت',
              ),
              onChanged: input.changeName,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'اكتب نوع القطعة' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: input.details,
              maxLines: 2,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'التعديل المطلوب',
                hintText: 'مثلاً: فيه قطع وعاوزه يتخيط',
              ),
              onChanged: input.changeDetails,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'اكتب التعديل المطلوب' : null,
            ),
            if (input.photo == null)
              OutlinedButton.icon(
                onPressed: onPickPhoto,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('ضيف صورة (اختياري)'),
              )
            else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(input.photo!.path),
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
              TextButton.icon(
                onPressed: onRemovePhoto,
                icon: const Icon(Icons.close),
                label: const Text('احذف الصورة'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
