import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niva/data/export/backup_crypto.dart';
import 'package:niva/data/export/export_service.dart';
import 'package:niva/data/local/app_database.dart';
import 'package:niva/data/repositories/routine_repository.dart';

void main() {
  // Each test opens two separate in-memory databases (a = old phone,
  // b = fresh phone) and closes both in tearDown, so this is safe.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('BackupCrypto', () {
    test('round trip', () async {
      final enc = await BackupCrypto.encrypt('{"hello":"wörld"}', 'secret1', iterations: 1000);
      expect(enc.startsWith('NIVA1.'), isTrue);
      expect(enc.contains('hello'), isFalse);
      expect(BackupCrypto.isEncrypted(enc), isTrue);
      expect(await BackupCrypto.decrypt(enc, 'secret1'), '{"hello":"wörld"}');
    });
    test('wrong password is rejected', () async {
      final enc = await BackupCrypto.encrypt('data', 'right-pass', iterations: 1000);
      expect(() => BackupCrypto.decrypt(enc, 'wrong-pass'), throwsA(isA<WrongPasswordException>()));
    });
    test('tampering is detected', () async {
      final enc = await BackupCrypto.encrypt('data', 'right-pass', iterations: 1000);
      final bad = '${enc.substring(0, enc.length - 6)}AAAAA=';
      expect(() => BackupCrypto.decrypt(bad, 'right-pass'), throwsA(isA<WrongPasswordException>()));
    });
    test('garbage is rejected, never crashes', () async {
      expect(() => BackupCrypto.decrypt('NIVA1.zzz', 'x'), throwsA(isA<WrongPasswordException>()));
      expect(BackupCrypto.isEncrypted('{"app":"Niva"}'), isFalse);
    });
    test('two encryptions of the same text differ (random salt/nonce)', () async {
      final a = await BackupCrypto.encrypt('same', 'password', iterations: 1000);
      final b = await BackupCrypto.encrypt('same', 'password', iterations: 1000);
      expect(a, isNot(b));
    });
  });

  group('Backup v2 export/import', () {
    late AppDatabase a, b;
    setUp(() async {
      a = AppDatabase.forTesting(NativeDatabase.memory());
      b = AppDatabase.forTesting(NativeDatabase.memory());
      await RoutineRepository(a).seedIfEmpty();
    });
    tearDown(() async {
      await a.close();
      await b.close();
    });

    test('restores routines (incl. time of day), history and extras on a fresh phone', () async {
      final repoA = RoutineRepository(a);
      final first = (await repoA.watchAllWithStatus().first).first;
      await repoA.updateRoutine(first.rule.copyWith(preferredTime: '07:30'));
      await repoA.recordCompletion(first.rule.id);
      final json = await buildExportJson(a, extras: {'user_name': 'Riya', 'cycle_len': 30});

      final result = await importWithExtras(b, json);
      expect(result.added, greaterThan(0));
      expect(result.extras['user_name'], 'Riya');
      expect(result.extras['cycle_len'], 30);

      final restored = await RoutineRepository(b).watchAllWithStatus().first;
      final same = restored.firstWhere((r) => r.rule.id == first.rule.id);
      expect(same.rule.preferredTime, '07:30');
      expect(same.completedToday, isTrue);
    });

    test('importing twice never duplicates', () async {
      final json = await buildExportJson(a);
      final first = await importWithExtras(b, json);
      final second = await importWithExtras(b, json);
      expect(first.added, greaterThan(0));
      expect(second.added, 0);
    });

    test('old "Ritua" backups still import; random JSON does not', () async {
      final json = (await buildExportJson(a)).replaceFirst('"Niva"', '"Ritua"');
      expect((await importWithExtras(b, json)).added, greaterThan(0));
      expect(() => importWithExtras(b, '{"app":"Other"}'), throwsA(isA<FormatException>()));
    });

    test('encrypted end-to-end', () async {
      final json = await buildExportJson(a, extras: {'user_name': 'Meera'});
      final enc = await BackupCrypto.encrypt(json, 'pass-123', iterations: 1000);
      final plain = await BackupCrypto.decrypt(enc, 'pass-123');
      final result = await importWithExtras(b, plain);
      expect(result.extras['user_name'], 'Meera');
    });
  });
}