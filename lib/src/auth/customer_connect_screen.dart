import 'package:flutter/material.dart';

import '../theme.dart';

class CustomerConnectScreen extends StatelessWidget {
  const CustomerConnectScreen({
    super.key,
    required this.busy,
    required this.onRetry,
    this.error,
  });

  final bool busy;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: FatlaColors.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.checkroom_outlined,
                    size: 44,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'فتلة',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  error ?? 'بنجهز مساحتك الخاصة...',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: FatlaColors.mutedText),
                ),
                const SizedBox(height: 24),
                if (busy) const CircularProgressIndicator(),
                if (!busy)
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('حاول تاني'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
