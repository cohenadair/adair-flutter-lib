import 'package:adair_flutter_lib/managers/manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:quiver/strings.dart';

import '../l10n/l10n.dart';
import '../utils/log.dart';
import '../wrappers/firebase_auth_wrapper.dart';

final _log = Log("AuthManager");

/// Coordinates auth flows that involve more than one call, such as signing in
/// and verifying the user, or signing out after every [Manager] has cleaned up
/// its per-user state.
///
/// Other auth functions (the current user, auth state changes, password reset
/// emails) are in [FirebaseAuthWrapper]. Anything that is a
/// true single call to Firebase Auth belongs there, not here; only add
/// methods to this class when they coordinate multiple steps.
class AuthManager {
  /// How long a single [Manager.onSignOut] can take before sign-out moves
  /// on, so an offline write can't block sign-out indefinitely.
  static const _onSignOutTimeout = Duration(seconds: 5);

  /// Part of the message thrown when a user's credential has expired or been
  /// revoked. The Android SDK reports this with a generic "unknown" code, so
  /// the message is the only way to identify it.
  static const _invalidCredentialMessage = "credential is no longer valid";

  static var _instance = AuthManager._();

  static AuthManager get get => _instance;

  @visibleForTesting
  static void set(AuthManager manager) => _instance = manager;

  @visibleForTesting
  static void reset() => _instance = AuthManager._();

  AuthManager._();

  var _managers = <Manager>[];

  /// Sets the managers whose [Manager.onSignOut] is called by [signOut].
  /// Called by `AdairFlutterLibApp` with its managers.
  set managers(List<Manager> managers) => _managers = managers;

  /// Signs in with [email] and [password], then runs [verification]. The user
  /// is signed out if either fails.
  ///
  /// Returns the error to show the user, or null if sign in was successful.
  Future<String?> signIn({
    required String email,
    required String password,
    Future<String?> Function()? verification,
  }) async {
    try {
      await FirebaseAuthWrapper.get.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      // Not logged; these are user errors, or ones the app can't fix.
      await signOut();
      return _signInErrorMessage(e.code);
    }
    return verifyCurrentUser(verification);
  }

  /// Runs [verification] for the user that is already signed in, and signs
  /// them out if it fails. A [verification] result that is null or empty is a
  /// success.
  ///
  /// Returns the error to show the user, or null if the user was verified.
  Future<String?> verifyCurrentUser(
    Future<String?> Function()? verification,
  ) async {
    String? error;
    try {
      error = await verification?.call();
    } on FirebaseAuthException catch (e) {
      error = _verificationErrorMessage(e);
    } catch (e, stackTrace) {
      _log.e(e, stackTrace: stackTrace, reason: "Post-sign in verification");
      error = L10n.get.lib.signInPageErrorGeneric;
    }

    if (isEmpty(error)) {
      return null;
    }

    // Something bad happened. Make sure we're signed out.
    await signOut();
    return error;
  }

  /// Calls [Manager.onSignOut] on every manager, in order, then signs the
  /// user out. A manager that fails, or takes longer than
  /// [_onSignOutTimeout], to clean up doesn't prevent sign-out.
  Future<void> signOut() async {
    for (final manager in _managers) {
      try {
        await manager.onSignOut().timeout(_onSignOutTimeout);
      } catch (e) {
        _log.e(e, reason: "Cleaning up ${manager.runtimeType} on sign-out");
      }
    }
    await FirebaseAuthWrapper.get.signOut();
  }

  String _verificationErrorMessage(FirebaseAuthException e) {
    // Expected errors, that aren't something the app can fix, aren't logged.
    switch (e.code) {
      case "internal-error":
        // A generic SDK-level catch-all that clears itself on retry and
        // carries no diagnostic value beyond what the code already says.
        return L10n.get.lib.signInPageErrorGeneric;
      case "network-request-failed":
        // The device is offline or the connection dropped.
        return L10n.get.lib.signInPageErrorNetworkFailed;
      case "user-disabled":
        return L10n.get.lib.signInPageErrorUserDisabled;
      case "user-token-expired":
      case "invalid-user-token":
        return L10n.get.lib.signInPageErrorTokenExpired;
    }

    if (e.message?.contains(_invalidCredentialMessage) ?? false) {
      return L10n.get.lib.signInPageErrorTokenExpired;
    }

    _log.e(e, reason: "Post-sign in verification");
    return L10n.get.lib.signInPageErrorGeneric;
  }

  // TODO: Should probably only handle common errors here, and the generic
  //  "unknown" text is enough for uncommon ones.
  String _signInErrorMessage(String code) {
    // Possible codes: https://pub.dev/documentation/firebase_auth/latest/firebase_auth/FirebaseAuth/signInWithEmailAndPassword.html
    switch (code) {
      case "invalid-email":
        return L10n.get.lib.signInPageErrorInvalidEmail;
      case "user-disabled":
        return L10n.get.lib.signInPageErrorUserDisabled;
      case "user-not-found":
        return L10n.get.lib.signInPageErrorUserNotFound;
      case "too-many-requests":
        return L10n.get.lib.signInPageErrorTooManyRequests;
      case "user-token-expired":
        return L10n.get.lib.signInPageErrorTokenExpired;
      case "network-request-failed":
        return L10n.get.lib.signInPageErrorNetworkFailed;
      case "INVALID_LOGIN_CREDENTIALS":
      case "invalid-credential":
      case "wrong-password":
        return L10n.get.lib.signInPageErrorInvalidCredentials;
      case "operation-not-allowed":
        return L10n.get.lib.signInPageErrorOperationNotAllowed;
      default:
        return L10n.get.lib.inputUnknownError(code);
    }
  }
}
