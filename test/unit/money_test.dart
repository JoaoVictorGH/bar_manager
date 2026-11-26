import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/core/utils/money.dart';

void main() {
  test('normaliza operaÃ§Ãµes monetÃ¡rias em centavos', () {
    expect(Money.fromDouble(0.1).cents, 10);
    expect(Money.fromDouble(10.999).value, 11);
    expect((Money.fromDouble(0.1) + Money.fromDouble(0.2)).cents, 30);
  });
}

