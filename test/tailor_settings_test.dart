import 'package:fatla/src/orders/tailor_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tailor logout requires confirmation', (tester) async {
    var logoutCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: TailorSettingsScreen(onLogout: () async => logoutCount++),
      ),
    );

    await tester.tap(find.widgetWithText(OutlinedButton, 'تسجيل الخروج'));
    await tester.pumpAndSettle();
    expect(
      find.text('هل أنت متأكد إنك عايز تخرج من حساب الخياط؟'),
      findsOneWidget,
    );

    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(logoutCount, 0);

    await tester.tap(find.widgetWithText(OutlinedButton, 'تسجيل الخروج'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'تسجيل الخروج'));
    await tester.pumpAndSettle();
    expect(logoutCount, 1);
  });
}
