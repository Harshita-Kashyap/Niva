import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../data/export/backup_crypto.dart';
import '../../data/export/export_service.dart';

/// Keys of SharedPreferences data that travel with a backup.
const backupPrefKeys = ['cycle_len', 'period_len', 'user_name', 'journal_v1', 'products_v1', 'lang'];

/// Backup / restore via the clipboard — no storage permission, works anywhere.
class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  Future<String?> _askPassword(BuildContext context, {required bool confirm, String? error}) {
    final a = TextEditingController(), b = TextEditingController();
    String? err = error; // outside the builder so it survives rebuilds
    return showDialog<String>(
      context: context,
      builder: (d) => StatefulBuilder(builder: (d, set) {
        return AlertDialog(
          title: Text(confirm ? 'Protect your backup' : 'Backup password'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(confirm
                ? 'Choose a password. There is no way to recover it — keep it somewhere safe.'
                : 'Enter the password you chose when you made this backup.'),
            const SizedBox(height: 12),
            TextField(controller: a, obscureText: true, autofocus: true, decoration: const InputDecoration(hintText: 'Password')),
            if (confirm) ...[
              const SizedBox(height: 8),
              TextField(controller: b, obscureText: true, decoration: const InputDecoration(hintText: 'Repeat password')),
            ],
            if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, style: TextStyle(color: Theme.of(d).colorScheme.error))),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                if (a.text.length < 6) {
                  set(() => err = 'At least 6 characters');
                  return;
                }
                if (confirm && a.text != b.text) {
                  set(() => err = 'Passwords don\'t match');
                  return;
                }
                Navigator.pop(d, a.text);
              },
              child: const Text('Continue'),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref, {required bool encrypted}) async {
    final messenger = ScaffoldMessenger.of(context);
    String? password;
    if (encrypted) {
      password = await _askPassword(context, confirm: true);
      if (password == null) return;
    }
    final prefs = await SharedPreferences.getInstance();
    final extras = <String, dynamic>{
      for (final k in backupPrefKeys)
        if (prefs.get(k) != null) k: prefs.get(k),
    };
    var text = await buildExportJson(ref.read(databaseProvider), extras: extras);
    if (encrypted) {
      messenger.showSnackBar(const SnackBar(content: Text('Encrypting…'), duration: Duration(seconds: 10)));
      text = await BackupCrypto.encrypt(text, password!);
    }
    await Clipboard.setData(ClipboardData(text: text));
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
          content: Text(encrypted
              ? 'Encrypted backup copied. Paste it into a note or message to yourself.'
              : 'Backup copied (not encrypted).')));
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    var text = (await Clipboard.getData('text/plain'))?.text ?? '';
    if (text.trim().isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('Clipboard is empty — copy your backup first.')));
      return;
    }
    try {
      if (BackupCrypto.isEncrypted(text)) {
        String? error;
        while (true) {
          if (!context.mounted) return;
          final pw = await _askPassword(context, confirm: false, error: error);
          if (pw == null) return;
          try {
            messenger.showSnackBar(const SnackBar(content: Text('Decrypting…'), duration: Duration(seconds: 8)));
            text = await BackupCrypto.decrypt(text, pw);
            messenger.clearSnackBars();
            break;
          } on WrongPasswordException {
            error = 'Wrong password — try again';
          }
        }
      }
      final result = await importWithExtras(ref.read(databaseProvider), text);
      final prefs = await SharedPreferences.getInstance();
      for (final k in backupPrefKeys) {
        final v = result.extras[k];
        if (v is int) await prefs.setInt(k, v);
        if (v is String) await prefs.setString(k, v);
      }
      // Re-read preference-backed state.
      ref.invalidate(cycleSettingsProvider);
      ref.invalidate(journalProvider);
      ref.invalidate(userNameProvider);
      ref.invalidate(productsProvider);
      ref.invalidate(settingsProvider);
      final n = result.added;
      messenger.showSnackBar(SnackBar(content: Text('Restored $n item${n == 1 ? '' : 's'}')));
    } on FormatException {
      messenger.showSnackBar(const SnackBar(content: Text('The clipboard doesn\'t contain a Niva backup')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not restore that backup')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    Widget tile(IconData i, String t, String sub, VoidCallback onTap) => ListTile(
          leading: Icon(i),
          title: Text(t, style: Theme.of(context).textTheme.bodyLarge),
          subtitle: Text(sub),
          onTap: onTap,
        );
    return Container(
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        tile(Icons.lock_outline, 'Encrypted backup', 'Password-protected copy of everything. Recommended.',
            () => _export(context, ref, encrypted: true)),
        Divider(color: colors.divider, height: 1),
        tile(Icons.copy_all_outlined, 'Plain backup', 'Readable JSON. Anyone who sees it can read it.',
            () => _export(context, ref, encrypted: false)),
        Divider(color: colors.divider, height: 1),
        tile(Icons.restore_outlined, 'Restore from clipboard', 'Works with encrypted and plain backups. Nothing is duplicated.',
            () => _restore(context, ref)),
      ]),
    );
  }
}
