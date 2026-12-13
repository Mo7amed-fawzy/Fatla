import 'dart:math' as math;

import 'package:flutter/material.dart';

class FatlaSplashScreen extends StatefulWidget {
  const FatlaSplashScreen({super.key, required this.child});

  final Widget child;

  @override
  State<FatlaSplashScreen> createState() => _FatlaSplashScreenState();
}

class _FatlaSplashScreenState extends State<FatlaSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2400),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _finished = true);
        }
      });
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return widget.child;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? const Color(0xFF1B100D) : const Color(0xFFFAF7F2);
    return Scaffold(
      backgroundColor: background,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final progress = _controller.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 260,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(
                        painter: _FatlaMarkPainter(
                          progress: progress,
                          dark: dark,
                        ),
                      ),
                      Opacity(
                        opacity: ((progress - 0.83) / 0.12).clamp(0.0, 1.0),
                        child: Image.asset(
                          dark
                              ? 'assets/branding/fatla_dark.jpg'
                              : 'assets/branding/fatla_light.jpg',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'فتلة',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FatlaMarkPainter extends CustomPainter {
  const _FatlaMarkPainter({required this.progress, required this.dark});

  final double progress;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 360);
    final tile = RRect.fromRectAndRadius(
      const Rect.fromLTWH(54, 54, 252, 252),
      const Radius.circular(58),
    );
    canvas.drawRRect(
      tile,
      Paint()..color = dark ? const Color(0xFF6A210D) : const Color(0xFFFDF9F3),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(58, 58, 244, 244),
        const Radius.circular(55),
      ),
      Paint()
        ..color = dark ? const Color(0xFF4D180C) : const Color(0xFFE4D3C8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final needleProgress = (progress / 0.30).clamp(0.0, 1.0);
    final needle = Path()
      ..moveTo(104, 257)
      ..lineTo(235, 105)
      ..quadraticBezierTo(246, 91, 254, 103)
      ..quadraticBezierTo(259, 111, 249, 122)
      ..lineTo(116, 247)
      ..close();
    canvas.drawPath(
      needle,
      Paint()
        ..color = (dark ? const Color(0xFFFFF7EC) : const Color(0xFF74200C))
            .withValues(alpha: needleProgress),
    );
    final eye = Path()
      ..moveTo(237, 118)
      ..quadraticBezierTo(244, 104, 250, 108)
      ..quadraticBezierTo(251, 112, 240, 124)
      ..close();
    canvas.drawPath(
      eye,
      Paint()
        ..color = (dark ? const Color(0xFF6A210D) : const Color(0xFFFDF9F3))
            .withValues(alpha: needleProgress),
    );

    final thread = Path()
      ..moveTo(174, 255)
      ..cubicTo(172, 226, 209, 212, 230, 197)
      ..cubicTo(268, 170, 268, 126, 239, 113)
      ..cubicTo(221, 105, 205, 129, 221, 134)
      ..cubicTo(245, 114, 216, 77, 181, 106)
      ..cubicTo(144, 138, 165, 179, 199, 199);
    final metric = thread.computeMetrics().first;
    final threadProgress = Curves.easeInOutCubic.transform(
      ((progress - 0.30) / 0.52).clamp(0.0, 1.0),
    );
    canvas.drawPath(
      metric.extractPath(0, math.max(0.001, metric.length * threadProgress)),
      Paint()
        ..color = dark ? const Color(0xFFD8932B) : const Color(0xFFA6630B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FatlaMarkPainter oldDelegate) =>
      progress != oldDelegate.progress || dark != oldDelegate.dark;
}
