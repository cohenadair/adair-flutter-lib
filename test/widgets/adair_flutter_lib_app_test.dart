import 'dart:async';

import 'package:adair_flutter_lib/pages/landing_page.dart';
import 'package:adair_flutter_lib/pages/sign_in_page.dart';
import 'package:adair_flutter_lib/utils/root.dart';
import 'package:adair_flutter_lib/widgets/adair_flutter_lib_app.dart';
import 'package:adair_flutter_lib/widgets/async_builder.dart';
import 'package:adair_flutter_lib/widgets/plain_splash_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../test_utils/finder.dart';
import '../test_utils/stubbed_managers.dart';

void main() {
  late StubbedManagers managers;

  List<MethodCall> systemUiCalls(WidgetTester tester) {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method.startsWith("SystemChrome.setEnabledSystemUI")) {
          calls.add(call);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return calls;
  }

  setUp(() {
    managers = StubbedManagers.create();
    when(managers.ioWrapper.isWeb).thenReturn(false);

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

  testWidgets("Root.get.buildContext is set", (tester) async {
    await tester.pumpWidget(
      AdairFlutterLibApp(homeBuilder: (_) => Text("Home")),
    );
    expect(Root.get.buildContext, isNotNull);
    verify(managers.appConfig.appName).called(1);
  });

  testWidgets("Landing page is shown while managers initialize", (
    tester,
  ) async {
    when(managers.subscriptionManager.init()).thenAnswer((_) => Future.value());
    when(managers.timeManager.init()).thenAnswer((_) => Future.value());

    await tester.pumpWidget(
      AdairFlutterLibApp(
        managers: [managers.subscriptionManager, managers.timeManager],
        homeBuilder: (_) => Text("Home"),
      ),
    );
    expect(find.byType(PlainSplashScreen), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text("Home"), findsOneWidget);
    verify(managers.subscriptionManager.init()).called(1);
    verify(managers.timeManager.init()).called(1);
  });

  testWidgets("Managers are registered with AuthManager for sign-out", (
    tester,
  ) async {
    when(managers.timeManager.init()).thenAnswer((_) => Future.value());

    await tester.pumpWidget(
      AdairFlutterLibApp(
        managers: [managers.timeManager],
        homeBuilder: (_) => Text("Home"),
      ),
    );
    await tester.pumpAndSettle();

    verify(managers.authManager.managers = [managers.timeManager]).called(1);
  });

  testWidgets("Landing page shows error when managers fail to initialize", (
    tester,
  ) async {
    when(
      managers.subscriptionManager.init(),
    ).thenAnswer((_) async => throw Exception("test-error"));

    await tester.pumpWidget(
      AdairFlutterLibApp(
        managers: [managers.subscriptionManager],
        homeBuilder: (_) => Text("Home"),
      ),
    );
    expect(find.byType(PlainSplashScreen), findsOneWidget);
    expect(find.byType(LandingPage), findsNothing);

    await tester.pumpAndSettle();
    expect(findFirst<LandingPage>(tester).hasError, isTrue);
    expect(find.text("Home"), findsNothing);
    verify(managers.subscriptionManager.init()).called(1);
  });

  testWidgets("Home page is shown when signInPageInfo is null", (tester) async {
    await tester.pumpWidget(
      AdairFlutterLibApp(
        signInPageInfo: null,
        homeBuilder: (_) => Text("Home"),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Home"), findsOneWidget);
  });

  testWidgets("Sign in page is shown when signInPageInfo is set", (
    tester,
  ) async {
    final authController = StreamController<User?>(sync: true);
    when(
      managers.firebaseAuthWrapper.authStateChanges(),
    ).thenAnswer((_) => authController.stream);

    await tester.pumpWidget(
      AdairFlutterLibApp(
        signInPageInfo: SignInPageInfo(),
        homeBuilder: (_) => Text("Home"),
      ),
    );

    // Ensure user is not signed in.
    authController.add(null);
    await tester.pumpAndSettle();

    expect(find.text("Email"), findsOneWidget);
    expect(find.text("Password"), findsOneWidget);
    expect(find.text("Home"), findsNothing);
  });

  testWidgets("Other lifecycle states do not show LandingPage", (tester) async {
    await tester.pumpWidget(
      AdairFlutterLibApp(homeBuilder: (_) => Text("Home")),
    );
    await tester.pumpAndSettle();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.scheduleWarmUpFrame();
    expect(find.byType(LandingPage), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
    tester.binding.scheduleWarmUpFrame();
    expect(find.byType(LandingPage), findsNothing);
  });

  testWidgets("onInit runs after managers initialize", (tester) async {
    when(managers.timeManager.init()).thenAnswer((_) => Future.value());

    var didInit = false;
    await tester.pumpWidget(
      AdairFlutterLibApp(
        managers: [managers.timeManager],
        onInit: () async {
          verify(managers.timeManager.init()).called(1);
          didInit = true;
        },
        homeBuilder: (_) => Text("Home"),
      ),
    );
    await tester.pumpAndSettle();

    expect(didInit, isTrue);
    expect(find.text("Home"), findsOneWidget);
  });

  testWidgets("Custom loading and error widgets are shown", (tester) async {
    await tester.pumpWidget(
      AdairFlutterLibApp(
        onInit: () => Future.error(Exception("Test")),
        isInitErrorFatal: true,
        loadingBuilder: (_) => Text("Loading"),
        errorBuilder: (_) => Text("Error"),
        homeBuilder: (_) => Text("Home"),
      ),
    );
    expect(find.text("Loading"), findsOneWidget);
    expect(find.byType(PlainSplashScreen), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text("Error"), findsOneWidget);
    expect(find.byType(LandingPage), findsNothing);
    expect(find.text("Home"), findsNothing);
    expect(findFirst<AsyncBuilder<void>>(tester).isErrorFatal, isTrue);
  });

  testWidgets("System UI is shown after init by default", (tester) async {
    final calls = systemUiCalls(tester);
    await tester.pumpWidget(
      AdairFlutterLibApp(homeBuilder: (_) => Text("Home")),
    );
    await tester.pumpAndSettle();
    expect(calls, isNotEmpty);
  });

  testWidgets("System UI is unchanged when showsSystemUiAfterInit is false", (
    tester,
  ) async {
    final calls = systemUiCalls(tester);
    await tester.pumpWidget(
      AdairFlutterLibApp(
        showsSystemUiAfterInit: false,
        homeBuilder: (_) => Text("Home"),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
  });

  testWidgets("Locales default to US and Canadian English", (tester) async {
    await tester.pumpWidget(
      AdairFlutterLibApp(homeBuilder: (_) => Text("Home")),
    );
    expect(findFirst<MaterialApp>(tester).supportedLocales, [
      Locale("en", "US"),
      Locale("en", "CA"),
    ]);
  });

  testWidgets("Locales can be overridden", (tester) async {
    await tester.pumpWidget(
      AdairFlutterLibApp(
        supportedLocales: [Locale("en"), Locale("es")],
        locale: Locale("es"),
        homeBuilder: (_) => Text("Home"),
      ),
    );
    final app = findFirst<MaterialApp>(tester);
    expect(app.supportedLocales, [Locale("en"), Locale("es")]);
    expect(app.locale, Locale("es"));
  });
}
