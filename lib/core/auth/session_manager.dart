import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/crash/app_error_reporter.dart';

/// Why a session ended.
enum SessionEndReason { logout, accountDeleted, expired }

/// Ends sessions and resets every user-scoped piece of state.
///
/// Logout, account deletion and token expiry (401) all go through
/// [endSession], so cached data from one user (the chatbot conversation,
/// the in-memory image cache, analytics identity) never leaks to the next.
///
/// It's also the router's `refreshListenable`: listeners are notified after
/// the session is cleared, so route guards re-run and protected screens
/// redirect to `/welcome`.
class SessionManager extends ChangeNotifier {
  SessionManager({required AuthSessionService authSessionService})
      : _authSessionService = authSessionService;

  final AuthSessionService _authSessionService;
  final List<FutureOr<void> Function()> _resetCallbacks = [];
  final List<FutureOr<void> Function()> _accountDeletedCallbacks = [];

  SessionEndReason? _pendingReason;
  Future<void>? _ending;

  /// Registers a callback that clears user-scoped state. Callbacks run on
  /// every session end, in registration order. A failure in one callback
  /// doesn't stop the others.
  void registerResetCallback(FutureOr<void> Function() callback) {
    _resetCallbacks.add(callback);
  }

  /// Registers a callback that removes what this phone keeps of an account
  /// after that account was deleted. It runs while the session still exists,
  /// so that it can find the data of the right person.
  void registerAccountDeletedCallback(FutureOr<void> Function() callback) {
    _accountDeletedCallbacks.add(callback);
  }

  bool get hasSession => _authSessionService.hasToken;

  /// Returns the reason of the last session end and clears it, so a
  /// message (for example, "session expired") is shown only once.
  SessionEndReason? consumeEndReason() {
    final reason = _pendingReason;
    _pendingReason = null;
    return reason;
  }

  /// Called when the API rejects the stored token. Concurrent 401s collapse
  /// into a single session end.
  void expireSession() {
    if (!_authSessionService.hasToken) return;
    unawaited(endSession(SessionEndReason.expired));
  }

  /// Clears the stored session, runs every reset callback and notifies
  /// listeners. Calls made while a previous end is in progress wait for it
  /// instead of running twice.
  Future<void> endSession(SessionEndReason reason) {
    final inFlight = _ending;
    if (inFlight != null) return inFlight;

    final future = _end(reason);
    _ending = future;
    return future.whenComplete(() => _ending = null);
  }

  Future<void> _end(SessionEndReason reason) async {
    if (reason == SessionEndReason.accountDeleted) {
      await _runAll(_accountDeletedCallbacks);
    }
    // Whatever the storage answers, the next person must not see this data.
    await _runAll([_authSessionService.clearSession, ..._resetCallbacks]);
    _pendingReason = reason;
    notifyListeners();
  }

  Future<void> _runAll(List<FutureOr<void> Function()> callbacks) async {
    for (final callback in callbacks) {
      try {
        await callback();
      } catch (e, stackTrace) {
        AppErrorReporter.record(
          'SessionManager: a step of the sign-out failed',
          error: e,
          stackTrace: stackTrace,
        );
      }
    }
  }
}
