import 'package:fatla/src/orders/widgets/tailor_entry_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('five title taps reveal the tailor entry', (tester) async {
    var openings = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            title: TailorEntryTitle(onOpen: () => openings++),
          ),
        ),
      ),
    );

    for (var tap = 0; tap < 4; tap++) {
      await tester.tap(find.text('طلباتي'));
      await tester.pump();
    }
    expect(openings, 0);

    await tester.tap(find.text('طلباتي'));
    await tester.pump();
    expect(openings, 1);
  });
}
