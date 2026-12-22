import 'dart:async';

import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/managers/auth_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/testable.dart';

void main() {
  late StubbedManagers managers;

  setUp(() async {
    managers = await StubbedManagers.create();
    AuthManager.reset();
    when(managers.firebaseAuthWrapper.signOut()).thenAnswer((_) async {});
  });

  tearDown(AuthManager.reset);

  stubSignIn(Future<UserCredential> Function(Invocation) answer) {
    when(
      managers.firebaseAuthWrapper.signInWithEmailAndPassword(
        email: anyNamed("email"),
        password: anyNamed("password"),
      ),
    ).thenAnswer(answer);
  }

  /// Runs [action] and returns everything it printed. [Log.e] falls back to
  /// `print` in debug mode (tests never reach Crashlytics), so this is the
  /// only way to verify whether an error was logged.
  Future<List<String>> capturePrints(Future<void> Function() action) async {
    final prints = <String>[];
    await runZoned(
      action,
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) => prints.add(line),
      ),
    );
    return prints;
  }

  Future<void> verifySignInError(
    WidgetTester tester,
    String code,
    String expected,
  ) async {
    await buildContext(tester);
    stubSignIn((_) => throw FirebaseAuthException(code: code));

    var isVerified = false;
    final error = await AuthManager.get.signIn(
      email: "test@test.com",
      password: "P4ssw0rd!",
      verification: () async {
        isVerified = true;
        return null;
      },
    );

    expect(error, expected);
    expect(isVerified, isFalse);
    verify(managers.firebaseAuthWrapper.signOut()).called(1);
  }

  Future<void> verifyVerificationError(
    WidgetTester tester,
    Object exception,
    String Function() expected, {
    required bool isLogged,
  }) async {
    await buildContext(tester);

    String? error;
    final prints = await capturePrints(() async {
      error = await AuthManager.get.verifyCurrentUser(() => throw exception);
    });

    expect(error, expected());
    expect(prints, isLogged ? isNotEmpty : isEmpty);
    verify(managers.firebaseAuthWrapper.signOut()).called(1);
  }

  test("signOut signs out when there are no managers", () async {
    await AuthManager.get.signOut();
    verify(managers.firebaseAuthWrapper.signOut()).called(1);
  });

  test(
    "signOut calls onSignOut on each manager in order, then signs out",
    () async {
      final first = MockManager();
      when(first.onSignOut()).thenAnswer((_) async {});
      final second = MockManager();
      when(second.onSignOut()).thenAnswer((_) async {});
      AuthManager.get.managers = [first, second];

      await AuthManager.get.signOut();

      verifyInOrder([
        first.onSignOut(),
        second.onSignOut(),
        managers.firebaseAuthWrapper.signOut(),
      ]);
    },
  );

  test("signOut still signs out when a manager's onSignOut throws", () async {
    final failing = MockManager();
    when(
      failing.onSignOut(),
    ).thenAnswer((_) => Future.error(Exception("cleanup failed")));
    final next = MockManager();
    when(next.onSignOut()).thenAnswer((_) async {});
    AuthManager.get.managers = [failing, next];

    await AuthManager.get.signOut();

    verify(next.onSignOut()).called(1);
    verify(managers.firebaseAuthWrapper.signOut()).called(1);
  });

  testWidgets("signOut still signs out when a manager's onSignOut times out", (
    tester,
  ) async {
    final hanging = MockManager();
    when(hanging.onSignOut()).thenAnswer((_) => Completer<void>().future);
    final next = MockManager();
    when(next.onSignOut()).thenAnswer((_) async {});
    AuthManager.get.managers = [hanging, next];

    var isSignedOut = false;
    unawaited(AuthManager.get.signOut().then((_) => isSignedOut = true));

    await tester.pump(const Duration(seconds: 4));
    expect(isSignedOut, isFalse);
    verifyNever(next.onSignOut());

    await tester.pump(const Duration(seconds: 1));
    expect(isSignedOut, isTrue);
    verify(next.onSignOut()).called(1);
    verify(managers.firebaseAuthWrapper.signOut()).called(1);
  });

  testWidgets("signIn fails with invalid-email", (tester) async {
    await verifySignInError(
      tester,
      "invalid-email",
      "Invalid email address format.",
    );
  });

  testWidgets("signIn fails with user-disabled", (tester) async {
    await verifySignInError(tester, "user-disabled", "User has been disabled.");
  });

  testWidgets("signIn fails with user-not-found", (tester) async {
    await verifySignInError(
      tester,
      "user-not-found",
      "No user exists with the given email address.",
    );
  });

  testWidgets("signIn fails with too-many-requests", (tester) async {
    await verifySignInError(
      tester,
      "too-many-requests",
      "Sign in has been throttled. Please try again later.",
    );
  });

  testWidgets("signIn fails with user-token-expired", (tester) async {
    await verifySignInError(
      tester,
      "user-token-expired",
      "Authentication has expired. Please try again.",
    );
  });

  testWidgets("signIn fails with network-request-failed", (tester) async {
    await verifySignInError(
      tester,
      "network-request-failed",
      "Please check your network connection and try again.",
    );
  });

  testWidgets("signIn fails with INVALID_LOGIN_CREDENTIALS", (tester) async {
    await verifySignInError(
      tester,
      "INVALID_LOGIN_CREDENTIALS",
      "Incorrect email and password combination.",
    );
  });

  testWidgets("signIn fails with invalid-credential", (tester) async {
    await verifySignInError(
      tester,
      "invalid-credential",
      "Incorrect email and password combination.",
    );
  });

  testWidgets("signIn fails with wrong-password", (tester) async {
    await verifySignInError(
      tester,
      "wrong-password",
      "Incorrect email and password combination.",
    );
  });

  testWidgets("signIn fails with operation-not-allowed", (tester) async {
    await verifySignInError(
      tester,
      "operation-not-allowed",
      "Email and password sign in is disabled for this app.",
    );
  });

  testWidgets("signIn fails with unknown-error", (tester) async {
    await verifySignInError(
      tester,
      "unknown-error",
      "Unknown error (unknown-error).",
    );
  });

  test("signIn succeeds without verification", () async {
    stubSignIn((_) async => MockUserCredential());

    expect(
      await AuthManager.get.signIn(
        email: "test@test.com",
        password: "P4ssw0rd!",
      ),
      isNull,
    );

    verify(
      managers.firebaseAuthWrapper.signInWithEmailAndPassword(
        email: "test@test.com",
        password: "P4ssw0rd!",
      ),
    ).called(1);
    verifyNever(managers.firebaseAuthWrapper.signOut());
  });

  test("signIn signs out when verification fails", () async {
    stubSignIn((_) async => MockUserCredential());

    expect(
      await AuthManager.get.signIn(
        email: "test@test.com",
        password: "P4ssw0rd!",
        verification: () async => "verification-error",
      ),
      "verification-error",
    );
    verify(managers.firebaseAuthWrapper.signOut()).called(1);
  });

  test("verifyCurrentUser succeeds when verification returns null", () async {
    expect(await AuthManager.get.verifyCurrentUser(() async => null), isNull);
    verifyNever(managers.firebaseAuthWrapper.signOut());
  });

  test("verifyCurrentUser succeeds when verification returns empty", () async {
    expect(await AuthManager.get.verifyCurrentUser(() async => ""), isNull);
    verifyNever(managers.firebaseAuthWrapper.signOut());
  });

  testWidgets("verifyCurrentUser internal-error is not logged", (tester) async {
    await verifyVerificationError(
      tester,
      FirebaseAuthException(code: "internal-error"),
      () => L10n.get.lib.signInPageErrorGeneric,
      isLogged: false,
    );
  });

  testWidgets("verifyCurrentUser network-request-failed is not logged", (
    tester,
  ) async {
    await verifyVerificationError(
      tester,
      FirebaseAuthException(code: "network-request-failed"),
      () => L10n.get.lib.signInPageErrorNetworkFailed,
      isLogged: false,
    );
  });

  testWidgets("verifyCurrentUser user-disabled is not logged", (tester) async {
    await verifyVerificationError(
      tester,
      FirebaseAuthException(code: "user-disabled"),
      () => L10n.get.lib.signInPageErrorUserDisabled,
      isLogged: false,
    );
  });

  testWidgets("verifyCurrentUser user-token-expired is not logged", (
    tester,
  ) async {
    await verifyVerificationError(
      tester,
      FirebaseAuthException(code: "user-token-expired"),
      () => L10n.get.lib.signInPageErrorTokenExpired,
      isLogged: false,
    );
  });

  testWidgets("verifyCurrentUser invalid-user-token is not logged", (
    tester,
  ) async {
    await verifyVerificationError(
      tester,
      FirebaseAuthException(code: "invalid-user-token"),
      () => L10n.get.lib.signInPageErrorTokenExpired,
      isLogged: false,
    );
  });

  testWidgets(
    "verifyCurrentUser invalid credential with an unknown code is not logged",
    (tester) async {
      await verifyVerificationError(
        tester,
        FirebaseAuthException(
          code: "unknown",
          message:
              "The user's credential is no longer valid. The user must sign in"
              " again.",
        ),
        () => L10n.get.lib.signInPageErrorTokenExpired,
        isLogged: false,
      );
    },
  );

  testWidgets("verifyCurrentUser other auth exceptions are logged", (
    tester,
  ) async {
    await verifyVerificationError(
      tester,
      FirebaseAuthException(code: "unknown", message: "Other"),
      () => L10n.get.lib.signInPageErrorGeneric,
      isLogged: true,
    );
  });

  testWidgets("verifyCurrentUser other exceptions are logged", (tester) async {
    await verifyVerificationError(
      tester,
      Exception("verification-exception"),
      () => L10n.get.lib.signInPageErrorGeneric,
      isLogged: true,
    );
  });
}
