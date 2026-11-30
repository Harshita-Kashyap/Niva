import 'dart:math';

final _rand = Random();

/// A short, sufficiently-unique local id: timestamp + random suffix.
/// Good enough for a single-device SQLite app; not a UUID.
String newId([String prefix = '']) {
  final ts = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final suffix = _rand.nextInt(0xFFFFFF).toRadixString(36);
  return prefix.isEmpty ? '$ts$suffix' : '${prefix}_$ts$suffix';
}
