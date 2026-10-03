import '../engine/engine_api.dart';

const nicknameMinLength = 3;
const nicknameMaxLength = 20;

final _allowed = RegExp(r'^[\p{L}\p{M}\p{N} ]+$', unicode: true);

/// Trim, collapse inner whitespace, 3–20 chars, letters/digits/space only
/// (Unicode letters allowed). Empty input => [defaultNickname].
/// Throws [NicknameInvalid] otherwise.
String normalizeNickname(String input, {required String defaultNickname}) {
  final n = input.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (n.isEmpty) return defaultNickname;
  final length = n.runes.length;
  if (length < nicknameMinLength) {
    throw const NicknameInvalid('Nama minimal 3 karakter.');
  }
  if (length > nicknameMaxLength) {
    throw const NicknameInvalid('Nama maksimal 20 karakter.');
  }
  if (!_allowed.hasMatch(n)) {
    throw const NicknameInvalid('Nama hanya boleh huruf, angka, dan spasi.');
  }
  return n;
}
