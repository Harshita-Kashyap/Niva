import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:cryptography/cryptography.dart';

class WrongPasswordException implements Exception {
  const WrongPasswordException();
  @override
  String toString() => 'Wrong password or damaged backup';
}

/// Password-protected backups: gzip → AES-256-GCM, key from PBKDF2-HMAC-SHA256.
/// Format: `NIVA1.` + base64( salt16 | nonce12 | ciphertext | mac16 ).
/// Plain (unencrypted) backups are just JSON and start with `{`.
class BackupCrypto {
  BackupCrypto._();

  static const prefix = 'NIVA1.';

  /// Raise [iterations] for production (default); tests lower it for speed.
  static Future<String> encrypt(String plain, String password, {int iterations = 150000}) async {
    final rnd = Random.secure();
    final salt = List<int>.generate(16, (_) => rnd.nextInt(256));
    final algo = AesGcm.with256bits();
    final key = await _key(password, salt, iterations);
    final nonce = algo.newNonce();
    final box = await algo.encrypt(gzip.encode(utf8.encode(plain)), secretKey: key, nonce: nonce);
    final bytes = <int>[...salt, ...box.concatenation()];
    return '$prefix${iterations.toRadixString(16)}.${base64.encode(bytes)}';
  }

  static bool isEncrypted(String text) => text.trimLeft().startsWith(prefix);

  static Future<String> decrypt(String text, String password) async {
    try {
      final body = text.trim().substring(prefix.length);
      final dot = body.indexOf('.');
      final iterations = int.parse(body.substring(0, dot), radix: 16);
      final bytes = base64.decode(body.substring(dot + 1));
      final salt = bytes.sublist(0, 16);
      final algo = AesGcm.with256bits();
      final key = await _key(password, salt, iterations);
      final box = SecretBox.fromConcatenation(bytes.sublist(16), nonceLength: 12, macLength: 16);
      return utf8.decode(gzip.decode(await algo.decrypt(box, secretKey: key)));
    } catch (_) {
      throw const WrongPasswordException();
    }
  }

  static Future<SecretKey> _key(String password, List<int> salt, int iterations) =>
      Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: iterations, bits: 256)
          .deriveKeyFromPassword(password: password, nonce: salt);
}
