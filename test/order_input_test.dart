import 'package:fatla/src/orders/order_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('one order supports at most 30 modification entries', () {
    final input = OrderInput();

    for (var index = 0; index < 40; index++) {
      input.addItem();
    }

    expect(input.items.length, 30);
    input.removeItem(input.items.first);
    expect(input.items.length, 29);
  });
}
