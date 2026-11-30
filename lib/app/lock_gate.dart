import 'package:flutter/material.dart';
import '../core/l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/security/authenticator.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import 'providers.dart';

final authenticatorProvider = Provider<Authenticator>((_) => LocalAuthenticator());

/// Covers the whole app with a lock screen when App lock is on:
/// at launch, and after 30 s in the background.
/// Fail-safe: if device authentication can't run, the person is offered
/// "Turn off app lock" so they can never be locked out of their own data.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> with WidgetsBindingObserver {
  bool _known = false; // have we read the preference yet?
  bool _locked = false;
  bool _busy = false;
  AuthResult? _last;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      final on = p.getBool('app_lock') ?? false;
      setState(() {
        _known = true;
        _locked = on;
      });
      if (on) _unlock();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _pausedAt = DateTime.now();
    if (state == AppLifecycleState.resumed) {
      final on = ref.read(settingsProvider).lockEnabled;
      if (on && !_locked && shouldRelock(pausedAt: _pausedAt, now: DateTime.now())) {
        setState(() => _locked = true);
        _unlock();
      }
      _pausedAt = null;
    }
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    final r = await ref.read(authenticatorProvider).authenticate('Unlock Niva');
    if (!mounted) return;
    setState(() {
      _busy = false;
      _last = r;
      if (r == AuthResult.success) _locked = false;
    });
  }

  Future<void> _turnOff() async {
    await ref.read(settingsProvider.notifier).setLock(false);
    if (mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    // Turning the lock off in settings must unlock immediately.
    ref.listen(settingsProvider, (prev, next) {
      if (!next.lockEnabled && _locked) setState(() => _locked = false);
    });
    if (!_known) return ColoredBox(color: AppColors.of(context).canvas);
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_locked)
          Positioned.fill(
            child: _LockScreen(busy: _busy, result: _last, onUnlock: _unlock, onTurnOff: _turnOff),
          ),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.busy, required this.result, required this.onUnlock, required this.onTurnOff});
  final bool busy;
  final AuthResult? result;
  final VoidCallback onUnlock;
  final VoidCallback onTurnOff;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: colors.canvas,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: colors.glow),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: colors.signature),
                    child: const Icon(Icons.lock_outline, color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(context.tr('locked'), style: text.displayMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    result == AuthResult.unavailable
                        ? 'Your phone\'s screen lock isn\'t available to Niva right now.'
                        : result == AuthResult.failed
                            ? 'That didn\'t work. Try again whenever you\'re ready.'
                            : 'Your routines and cycle are private.',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (result != AuthResult.unavailable)
                    FilledButton.icon(
                      onPressed: busy ? null : onUnlock,
                      icon: const Icon(Icons.fingerprint),
                      label: Text(context.tr('unlock')),
                    ),
                  if (result == AuthResult.unavailable) ...[
                    FilledButton(onPressed: onTurnOff, child: const Text('Turn off app lock')),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(onPressed: onUnlock, child: const Text('Try again')),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
