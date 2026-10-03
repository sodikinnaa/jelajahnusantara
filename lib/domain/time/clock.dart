// Pure Dart time abstractions. All domain time reads go through [Clock].

abstract interface class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();
  @override
  DateTime now() => DateTime.now();
}

/// Mutable clock for tests (also used by app-level integration tests).
class FakeClock implements Clock {
  FakeClock(this._now);
  DateTime _now;

  @override
  DateTime now() => _now;

  void set(DateTime value) => _now = value;
  void advance(Duration d) => _now = _now.add(d);
}

String _two(int v) => v.toString().padLeft(2, '0');

/// Calendar key `YYYY-MM-DD` of [t]'s own (device-local) calendar date.
String dateKeyOf(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${_two(t.month)}-${_two(t.day)}';

/// Parses a date key into a UTC midnight (DST-free arithmetic).
DateTime _utcOfKey(String key) {
  final p = key.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// Whole calendar days from [from] to [to] (negative when [to] is earlier).
int daysBetweenKeys(String from, String to) =>
    _utcOfKey(to).difference(_utcOfKey(from)).inDays;

/// Seconds until the next local midnight after [now].
int secondsUntilNextLocalMidnight(DateTime now) {
  final next = now.isUtc
      ? DateTime.utc(now.year, now.month, now.day + 1)
      : DateTime(now.year, now.month, now.day + 1);
  final s = next.difference(now).inSeconds;
  return s < 0 ? 0 : s;
}
