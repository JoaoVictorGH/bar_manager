/// Valor monetário representado internamente em centavos.
class Money {
  const Money._(this.cents);

  factory Money.fromCents(int cents) => Money._(cents);

  factory Money.fromDouble(double value) {
    if (!value.isFinite) throw ArgumentError.value(value, 'value');
    return Money._((value * 100).round());
  }

  final int cents;

  double get value => cents / 100;

  Money operator +(Money other) => Money._(cents + other.cents);
  Money operator -(Money other) => Money._(cents - other.cents);

  static double normalize(double value) => Money.fromDouble(value).value;
}
