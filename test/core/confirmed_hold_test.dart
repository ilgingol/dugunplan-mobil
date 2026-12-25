import 'package:dugunplan/core/model/confirmed_hold.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AC-8.12 son onaylı değer saklanır; bekleyen değiştirmez', () {
    final hold = ConfirmedHold<int>();
    expect(hold.value, isNull);
    hold.update(1, pending: true);
    expect(hold.value, isNull);
    hold.update(2, pending: false);
    expect(hold.value, 2);
    hold.update(3, pending: true);
    expect(hold.value, 2);
    hold.update(4, pending: false);
    expect(hold.value, 4);
    hold.reset();
    expect(hold.value, isNull);
  });
}
