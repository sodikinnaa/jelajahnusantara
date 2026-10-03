import 'dart:math';

abstract interface class IdGenerator {
  String newId();
}

/// Random UUID-v4-shaped ids from a cryptographically secure source.
class RandomIdGenerator implements IdGenerator {
  RandomIdGenerator([Random? random]) : _random = random ?? Random.secure();
  final Random _random;

  @override
  String newId() {
    final b = List<int>.generate(16, (_) => _random.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}'
        '-${h.substring(16, 20)}-${h.substring(20)}';
  }
}

/// Predictable ids for tests: `prefix-1`, `prefix-2`, ...
class SequentialIdGenerator implements IdGenerator {
  SequentialIdGenerator({this.prefix = 'id'});
  final String prefix;
  int _n = 0;

  @override
  String newId() => '$prefix-${++_n}';
}
