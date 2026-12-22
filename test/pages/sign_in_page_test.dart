import 'dart:async';

import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/pages/landing_page.dart';
import 'package:adair_flutter_lib/pages/sign_in_page.dart';
import 'package:adair_flutter_lib/utils/dialog.dart';
import 'package:adair_flutter_lib/widgets/button.dart';
import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:adair_flutter_lib/widgets/plain_splash_screen.dart';
import 'package:adair_flutter_lib/widgets/tinted_svg_picture.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/finder.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/testable.dart';
import '../test_utils/widget.dart';

void main() {
  late StubbedManagers managers;
  late StreamController<User?> authController;

  setUp(() async {
    managers = await StubbedManagers.create();

    authController = StreamController<User?>(sync: true);
    when(
      managers.firebaseAuthWrapper.authStateChanges(),
    ).thenAnswer((_) => authController.stream);
    when(managers.firebaseAuthWrapper.currentUser).thenReturn(MockUser());

    when(managers.packageInfoWrapper.fromPlatform()).thenAnswer(
      (_) => Future.value(
        PackageInfo(
          appName: "Test",
          packageName: "com.test",
          version: "1.0.0",
          buildNumber: "1",
        ),
      ),
    );
  });

  enterEmailAndPassword(WidgetTester tester) async {
    await enterTextAndSettle(
      tester,
      find.widgetWithText(TextField, "Email"),
      "test@test.com",
    );
    await enterTextAndSettle(
      tester,
      find.widgetWithText(TextField, "Password"),
      "P4ssw0rd!",
    );
    expect(findFirst<Button>(tester).onPressed, isNotNull);
  }

  stubSignIn(Future<String?> Function(Invocation) answer) {
    when(
      managers.authManager.signIn(
        email: anyNamed("email"),
        password: anyNamed("password"),
        verification: anyNamed("verification"),
      ),
    ).thenAnswer(answer);
  }

  stubVerifyCurrentUser(Future<String?> Function(Invocation) answer) {
    when(managers.authManager.verifyCurrentUser(any)).thenAnswer(answer);
  }

  openResetPasswordDialog(WidgetTester tester) async {
    await tapAndSettle(
      tester,
      find.widgetWithText(TextButton, "Reset Password"),
    );
  }

  stubSendReset(Future<void> Function(Invocation) answer) {
    when(
      managers.firebaseAuthWrapper.sendPasswordResetEmail(
        email: anyNamed("email"),
      ),
    ).thenAnswer(answer);
  }

  Future<void> pumpSignInPage(WidgetTester tester, [SignInPageInfo? info]) {
    return pumpContext(
      tester,
      (_) => SignInPage(
        info: info ?? SignInPageInfo(),
        homeBuilder: (_) => Text("HOME"),
      ),
    );
  }

  Future<void> pumpNotSignedIn(
    WidgetTester tester, [
    SignInPageInfo? info,
    String? homeText,
  ]) async {
    await pumpContext(
      tester,
      useMaterial3: true,
      (_) => SignInPage(
        info: info ?? SignInPageInfo(),
        homeBuilder: (_) => Text(homeText ?? ""),
      ),
    );
    authController.add(null);
    await tester.pump();
  }

  testWidgets("No text input", (tester) async {
    await pumpNotSignedIn(tester);
    expect(findFirst<Button>(tester).onPressed, isNull);
    expect(find.byType(Loading), findsNothing);
  });

  testWidgets("Sign in button is enabled when input is valid", (tester) async {
    await pumpNotSignedIn(tester);

    await enterTextAndSettle(
      tester,
      find.widgetWithText(TextField, "Email"),
      "test@test.com",
    );
    expect(findFirst<Button>(tester).onPressed, isNull);

    await enterTextAndSettle(
      tester,
      find.widgetWithText(TextField, "Password"),
      "P4ssw0rd!",
    );
    expect(findFirst<Button>(tester).onPressed, isNotNull);
  });

  testWidgets("Signing in", (tester) async {
    await pumpNotSignedIn(tester);
    await enterEmailAndPassword(tester);

    stubSignIn((_) => Future.delayed(const Duration(seconds: 1), () => null));
    await tester.tap(find.byType(Button));
    await tester.pump();

    expect(findFirst<Button>(tester).onPressed, isNull);
    expect(find.byType(Loading), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets("Sign in form is shown when auth emits a user while signing in", (
    tester,
  ) async {
    await pumpNotSignedIn(tester, SignInPageInfo(), "HOME");
    await enterEmailAndPassword(tester);

    stubSignIn((_) => Future.delayed(const Duration(seconds: 1), () => null));
    await tester.tap(find.byType(Button));
    await tester.pump();

    // Firebase emits user mid-sign-in. Form should stay visible, not home.
    authController.add(MockUser());
    await tester.pump();

    expect(find.byType(TextField), findsWidgets);
    expect(find.text("HOME"), findsNothing);

    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets("Custom logo", (tester) async {
    await pumpNotSignedIn(tester, SignInPageInfo(logo: Text("TEST LOGO")));
    expect(find.text("TEST LOGO"), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets("Default logo", (tester) async {
    when(managers.appConfig.signInLogo).thenReturn("assets/logo.svg");
    await pumpNotSignedIn(tester, SignInPageInfo(logo: null));
    expect(
      tester.widget<TintedSvgPicture>(find.byType(TintedSvgPicture)).asset,
      "assets/logo.svg",
    );
  });

  testWidgets("Firebase auth state error", (tester) async {
    await pumpNotSignedIn(tester);
    await tester.pump();

    authController.addError("test-error");
    await tester.pump();
    expect(findFirst<LandingPage>(tester).hasError, isTrue);
  });

  testWidgets("Firebase auth state waiting", (tester) async {
    await pumpContext(
      tester,
      (_) => SignInPage(info: SignInPageInfo(), homeBuilder: (_) => Text("")),
    );

    expect(find.byType(PlainSplashScreen), findsOneWidget);
  });

  testWidgets("Firebase auth state not authorized", (tester) async {
    await pumpContext(
      tester,
      (_) => SignInPage(info: SignInPageInfo(), homeBuilder: (_) => Text("H")),
    );

    authController.add(null);
    await tester.pump();

    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text("H"), findsNothing);
  });

  testWidgets("Firebase auth state authorized", (tester) async {
    await pumpContext(
      tester,
      (_) => SignInPage(info: SignInPageInfo(), homeBuilder: (_) => Text("")),
    );
    await tester.pump();

    authController.add(MockUser());
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.text(""), findsOneWidget);
  });

  testWidgets(
    "PlainSplashScreen is shown while auto-initializing when user is already signed in",
    (tester) async {
      stubVerifyCurrentUser(
        (_) => Future.delayed(const Duration(seconds: 1), () => null),
      );
      await pumpSignInPage(tester);
      await tester.pump();

      authController.add(MockUser());
      await tester.pump();

      expect(find.byType(PlainSplashScreen), findsOneWidget);
      expect(find.text("HOME"), findsNothing);

      await tester.pumpAndSettle(const Duration(seconds: 1));
    },
  );

  testWidgets("Auto-init verifies the user with postSignInVerification", (
    tester,
  ) async {
    Future<String?> verification() => Future.value(null);
    await pumpSignInPage(
      tester,
      SignInPageInfo(postSignInVerification: verification),
    );
    await tester.pump();

    authController.add(MockUser());
    await tester.pumpAndSettle();

    verify(managers.authManager.verifyCurrentUser(verification)).called(1);
    expect(find.text("HOME"), findsOneWidget);
  });

  testWidgets("Auto-init error is shown on the sign in form", (tester) async {
    stubVerifyCurrentUser((_) async {
      authController.add(null);
      return "auto-init-error";
    });
    await pumpSignInPage(tester);
    await tester.pump();

    authController.add(MockUser());
    await tester.pumpAndSettle();

    expect(find.text("auto-init-error"), findsOneWidget);
    expect(find.text("HOME"), findsNothing);
  });

  testWidgets("Auto-init does not verify the user twice", (tester) async {
    stubVerifyCurrentUser(
      (_) => Future.delayed(const Duration(seconds: 1), () => null),
    );
    await pumpSignInPage(tester);
    await tester.pump();

    authController.add(MockUser());
    await tester.pump();
    await tester.pump();

    verify(managers.authManager.verifyCurrentUser(any)).called(1);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets("Auto-init is re-triggered after sign out and re-auth", (
    tester,
  ) async {
    await pumpSignInPage(tester);
    await tester.pump();

    authController.add(MockUser());
    await tester.pumpAndSettle();
    verify(managers.authManager.verifyCurrentUser(any)).called(1);

    authController.add(null);
    await tester.pumpAndSettle();

    authController.add(MockUser());
    await tester.pumpAndSettle();
    verify(managers.authManager.verifyCurrentUser(any)).called(1);
    expect(find.text("HOME"), findsOneWidget);
  });

  testWidgets("Auto-init does not run when currentUser is already null", (
    tester,
  ) async {
    await pumpSignInPage(tester);
    await tester.pump();

    when(managers.firebaseAuthWrapper.currentUser).thenReturn(null);
    authController.add(MockUser());
    await tester.pumpAndSettle();

    verifyNever(managers.authManager.verifyCurrentUser(any));
    expect(find.text("HOME"), findsNothing);
  });

  testWidgets("Sign in error is shown", (tester) async {
    await pumpNotSignedIn(tester, SignInPageInfo(), "HOME");
    await enterEmailAndPassword(tester);

    stubSignIn((_) async => "sign-in-error");
    await tester.tap(find.byType(Button));
    await tester.pumpAndSettle();

    expect(findFirst<Button>(tester).onPressed, isNotNull);
    expect(find.byType(Loading), findsNothing);
    expect(find.text("sign-in-error"), findsOneWidget);
    expect(find.text("P4ssw0rd!"), findsOneWidget);
    expect(find.text("HOME"), findsNothing);
  });

  testWidgets("Sign in passes along the input and clears the password", (
    tester,
  ) async {
    Future<String?> verification() => Future.value(null);
    await pumpNotSignedIn(
      tester,
      SignInPageInfo(postSignInVerification: verification),
    );
    await enterEmailAndPassword(tester);

    await tester.tap(find.byType(Button));
    await tester.pumpAndSettle();

    verify(
      managers.authManager.signIn(
        email: "test@test.com",
        password: "P4ssw0rd!",
        verification: verification,
      ),
    ).called(1);
    expect(find.text("P4ssw0rd!"), findsNothing);
  });

  testWidgets("Reset password button is visible", (tester) async {
    await pumpNotSignedIn(tester);
    expect(find.widgetWithText(TextButton, "Reset Password"), findsOneWidget);
  });

  testWidgets("Tapping reset password button opens dialog", (tester) async {
    await pumpNotSignedIn(tester);
    await openResetPasswordDialog(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets("Reset password dialog send button disabled with empty email", (
    tester,
  ) async {
    await pumpNotSignedIn(tester);
    await openResetPasswordDialog(tester);
    expect(findFirstWithText<DialogButton>(tester, "Reset").isEnabled, isFalse);
  });

  testWidgets("Reset password dialog is pre-filled with sign-in email", (
    tester,
  ) async {
    await pumpNotSignedIn(tester);
    await enterTextAndSettle(
      tester,
      find.widgetWithText(TextField, "Email"),
      "test@test.com",
    );
    await openResetPasswordDialog(tester);

    final dialogEmailField = tester.widget<TextField>(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(TextField, "Email"),
      ),
    );
    expect(dialogEmailField.controller!.text, "test@test.com");
  });

  testWidgets("Reset password dialog send button enabled with valid email", (
    tester,
  ) async {
    await pumpNotSignedIn(tester);
    await openResetPasswordDialog(tester);
    await enterTextAndSettle(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(TextField, "Email"),
      ),
      "test@test.com",
    );
    expect(findFirstWithText<DialogButton>(tester, "Reset").isEnabled, isTrue);
  });

  testWidgets("Reset password dialog shows loading while sending", (
    tester,
  ) async {
    await pumpNotSignedIn(tester);
    await openResetPasswordDialog(tester);
    await enterTextAndSettle(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(TextField, "Email"),
      ),
      "test@test.com",
    );

    stubSendReset((_) => Future.delayed(const Duration(seconds: 1), () {}));

    await tester.tap(find.widgetWithText(TextButton, "Reset"));
    await tester.pump();

    expect(find.byType(Loading), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets("Reset password dialog shows confirmation after success", (
    tester,
  ) async {
    await pumpNotSignedIn(tester);
    await openResetPasswordDialog(tester);
    await enterTextAndSettle(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(TextField, "Email"),
      ),
      "test@test.com",
    );

    stubSendReset((_) async {});

    await tapAndSettle(tester, find.widgetWithText(TextButton, "Reset"));

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      findsNothing,
    );
    expect(find.widgetWithText(TextButton, "Ok"), findsOneWidget);
  });

  testWidgets("Reset password dialog shows error after failure", (
    tester,
  ) async {
    await pumpNotSignedIn(tester);
    await openResetPasswordDialog(tester);
    await enterTextAndSettle(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(TextField, "Email"),
      ),
      "test@test.com",
    );

    stubSendReset((_) => throw FirebaseAuthException(code: "unknown-error"));

    await tapAndSettle(tester, find.widgetWithText(TextButton, "Reset"));
    expect(find.byType(Loading), findsNothing);
    expect(find.text("Unknown error (unknown-error)."), findsOneWidget);
  });

  testWidgets(
    "Reset password dialog shows FirebaseFunctionsException message details",
    (tester) async {
      await pumpNotSignedIn(tester);
      await openResetPasswordDialog(tester);
      await enterTextAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextField, "Email"),
        ),
        "test@test.com",
      );

      stubSendReset(
        // ignore: invalid_use_of_protected_member
        (_) => throw FirebaseFunctionsException(
          code: "failed-precondition",
          message: "Tenant is not configured for password reset emails.",
        ),
      );

      await tapAndSettle(tester, find.widgetWithText(TextButton, "Reset"));
      expect(find.byType(Loading), findsNothing);
      expect(
        find.text("Tenant is not configured for password reset emails."),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    "Reset password dialog shows unavailable message when the email fails to send",
    (tester) async {
      await pumpNotSignedIn(tester);
      await openResetPasswordDialog(tester);
      await enterTextAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextField, "Email"),
        ),
        "test@test.com",
      );

      stubSendReset(
        // ignore: invalid_use_of_protected_member
        (_) => throw FirebaseFunctionsException(
          code: "unavailable",
          message: "Failed to send password reset email.",
        ),
      );

      await tapAndSettle(tester, find.widgetWithText(TextButton, "Reset"));
      expect(find.byType(Loading), findsNothing);
      expect(
        find.text("We couldn't send the reset email. Please try again later."),
        findsOneWidget,
      );
      expect(find.text("Failed to send password reset email."), findsNothing);
    },
  );

  testWidgets(
    "Reset password dialog shows generic error for unknown exception",
    (tester) async {
      await pumpNotSignedIn(tester);
      await openResetPasswordDialog(tester);
      await enterTextAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextField, "Email"),
        ),
        "test@test.com",
      );

      stubSendReset((_) => throw Exception("unexpected error"));

      await tapAndSettle(tester, find.widgetWithText(TextButton, "Reset"));
      expect(find.byType(Loading), findsNothing);
      expect(find.text(L10n.get.lib.signInPageErrorGeneric), findsOneWidget);
    },
  );

  testWidgets("Reset password dialog cancel closes dialog", (tester) async {
    await pumpNotSignedIn(tester);
    await openResetPasswordDialog(tester);
    await tapAndSettle(tester, find.widgetWithText(TextButton, "Cancel"));
    expect(find.byType(AlertDialog), findsNothing);
  });
}
