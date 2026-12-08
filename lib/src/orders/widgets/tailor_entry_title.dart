import 'package:flutter/material.dart';

class TailorEntryTitle extends StatefulWidget {
  const TailorEntryTitle({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  State<TailorEntryTitle> createState() => _TailorEntryTitleState();
}

class _TailorEntryTitleState extends State<TailorEntryTitle> {
  int _tapCount = 0;
  DateTime? _firstTap;

  void _handleTap() {
    final now = DateTime.now();
    if (_firstTap == null ||
        now.difference(_firstTap!) > const Duration(seconds: 5)) {
      _tapCount = 0;
      _firstTap = now;
    }
    _tapCount++;
    if (_tapCount == 5) {
      _tapCount = 0;
      _firstTap = null;
      widget.onOpen();
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: _handleTap,
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Text('طلباتي'),
    ),
  );
}
