// Platform-stable hashing / PRNG (identical on VM and web). Never use
// String.hashCode or dart:math Random(seed) for persisted determinism.
import 'dart:convert';

/// 32-bit FNV-1a over the UTF-8 bytes of [input].
int fnv1a32(String input) {
  var h = 0x811c9dc5;
  for (final byte in utf8.encode(input)) {
    h ^= byte;
    // h * 16777619 mod 2^32, split so it stays exact in JS doubles:
    // 16777619 = 2^24 + 403.
    h = ((h * 403) + ((h & 0xff) << 24)) & 0xffffffff;
  }
  return h;
}

/// xorshift32 PRNG with 32-bit masking at every step.
class DeterministicRandom {
  DeterministicRandom(int seed)
    : _state = (seed & 0xffffffff) == 0 ? 0x9e3779b9 : seed & 0xffffffff;

  factory DeterministicRandom.fromString(String seed) =>
      DeterministicRandom(fnv1a32(seed));

  int _state;

  int nextUint32() {
    var x = _state;
    x ^= (x << 13) & 0xffffffff;
    x ^= x >> 17;
    x ^= (x << 5) & 0xffffffff;
    _state = x & 0xffffffff;
    return _state;
  }

  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max');
    return nextUint32() % max;
  }

  /// Fisher–Yates shuffle into a new list.
  List<T> shuffled<T>(Iterable<T> items) {
    final list = items.toList();
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final t = list[i];
      list[i] = list[j];
      list[j] = t;
    }
    return list;
  }
}
