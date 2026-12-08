import 'package:fatla/src/auth/auth_screen.dart';
import 'package:fatla/src/auth/tailor_portal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tailor login accepts a username instead of an email', (
    tester,
  ) async {
    String? submittedUsername;
    String? submittedPassword;
    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          onLogin: (username, password) async {
            submittedUsername = username;
            submittedPassword = password;
          },
          onBack: () {},
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'اسم المستخدم'),
      ' ريمون ',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'كلمة السر'),
      'example-password',
    );
    await tester.tap(find.text('دخول الخياط').last);
    await tester.pump();

    expect(submittedUsername, 'ريمون');
    expect(submittedPassword, 'example-password');
  });

  testWidgets('leaving tailor login returns to customer screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const TailorPortal(),
                  ),
                ),
                child: const Text('شاشة العميل'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('شاشة العميل'));
    await tester.pumpAndSettle();
    expect(find.text('دخول الخياط'), findsWidgets);

    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();
    expect(find.text('شاشة العميل'), findsOneWidget);

    await tester.tap(find.text('شاشة العميل'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('شاشة العميل'), findsOneWidget);
  });
}
