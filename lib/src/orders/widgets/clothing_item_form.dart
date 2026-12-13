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
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'قطعة ${index + 1}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    tooltip: 'احذف القطعة',
                    onPressed: onRemove,
                    icon: Icon(
                      Icons.delete_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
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
                child: SizedBox(
                  width: double.infinity,
                  height: 144,
                  child: Image.file(File(input.photo!.path), fit: BoxFit.cover),
                ),
              ),
              TextButton.icon(
                onPressed: onRemovePhoto,
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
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
