import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

enum AuthResult { success, failed, unavailable }

/// Thin seam over device authentication so the lock logic is testable.
abstract class Authenticator {
  Future<AuthResult> authenticate(String reason);
}

/// Uses the phone's own screen lock (fingerprint / face / PIN / pattern).
/// Niva never stores a password or PIN of its own.
class LocalAuthenticator implements Authenticator {
  final _auth = LocalAuthentication();

  @override
  Future<AuthResult> authenticate(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) return AuthResult.unavailable;
      final ok = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
      );
      return ok ? AuthResult.success : AuthResult.failed;
    } on PlatformException catch (e) {
      // Wrong attempts return false (not an exception). A PlatformException means
      // the *setup* is the problem (no screen lock, not enrolled, activity not a
      // FragmentActivity …) — except a temporary lock-out after too many tries.
      const temporary = {'LockedOut', 'PermanentlyLockedOut'};
      return temporary.contains(e.code) ? AuthResult.failed : AuthResult.unavailable;
    } catch (_) {
      return AuthResult.unavailable;
    }
  }
}

/// True when the app should lock again after being in the background.
bool shouldRelock({required DateTime? pausedAt, required DateTime now, Duration grace = const Duration(seconds: 30)}) =>
    pausedAt != null && now.difference(pausedAt) > grace;
