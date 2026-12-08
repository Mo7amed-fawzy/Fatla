import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../clothing_order.dart';
import '../order_repository.dart';

class OrderPhotosSheet extends StatefulWidget {
  const OrderPhotosSheet({
    super.key,
    required this.order,
    required this.photoPaths,
    required this.title,
    this.orderRepository,
  });

  final ClothingOrder order;
  final List<String> photoPaths;
  final String title;
  final OrderRepository? orderRepository;

  @override
  State<OrderPhotosSheet> createState() => _OrderPhotosSheetState();
}

class _OrderPhotosSheetState extends State<OrderPhotosSheet> {
  late final _repository = widget.orderRepository ?? const OrderRepository();
  late Future<List<Uint8List>> _photos;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _photos = Future.wait(
      widget.photoPaths.map(
        (path) => _repository.photoBytes(widget.order, path),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'صور ${widget.title}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'إغلاق الصور',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Uint8List>>(
                future: _photos,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: FilledButton.tonal(
                        onPressed: () => setState(_load),
                        child: const Text('ما قدرناش نفتح الصور · حاول تاني'),
                      ),
                    );
                  }
                  final photos = snapshot.data;
                  if (photos == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return PageView.builder(
                    itemCount: photos.length,
                    onPageChanged: (index) => setState(() => _index = index),
                    itemBuilder: (context, index) => InteractiveViewer(
                      child: Image.memory(
                        photos[index],
                        fit: BoxFit.contain,
                        gaplessPlayback: true,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Text('${_index + 1} / ${widget.photoPaths.length}'),
          ],
        ),
      ),
    );
  }
}
