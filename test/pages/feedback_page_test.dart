import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:adair_flutter_lib/managers/email_manager.dart';
import 'package:adair_flutter_lib/pages/feedback_page.dart';
import 'package:adair_flutter_lib/widgets/checkbox_input.dart';
import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:adair_flutter_lib/widgets/restricted_width.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/testable.dart';
import '../test_utils/widget.dart';

void main() {
  late StubbedManagers managers;
  late MockCustomerInfo customerInfo;
  late MockEntitlementInfos entitlements;
  late _FakeFile file;

  void stubSend(EmailSendResult result) {
    when(
      managers.emailManager.send(
        appName: anyNamed("appName"),
        replyToEmail: anyNamed("replyToEmail"),
        replyToName: anyNamed("replyToName"),
        subject: anyNamed("subject"),
        text: anyNamed("text"),
        userMessage: anyNamed("userMessage"),
        attachments: anyNamed("attachments"),
        isSpamFilterEnabled: anyNamed("isSpamFilterEnabled"),
      ),
    ).thenAnswer((_) async => result);
  }

  setUp(() async {
    managers = await StubbedManagers.create();
    managers.stubIosDeviceInfo();

    when(managers.contactInfoManager.name).thenReturn("Name");
    when(managers.contactInfoManager.email).thenReturn("a@b.com");
    when(managers.contactInfoManager.setName(any)).thenAnswer((_) async {});
    when(managers.contactInfoManager.setEmail(any)).thenAnswer((_) async {});
    when(managers.propertiesManager.supportEmail).thenReturn("help@test.com");
    when(managers.packageInfoWrapper.fromPlatform()).thenAnswer(
      (_) async => PackageInfo(
        appName: "Test App",
        packageName: "test",
        version: "1.2.3",
        buildNumber: "4",
      ),
    );

    entitlements = MockEntitlementInfos();
    when(entitlements.active).thenReturn({});
    customerInfo = MockCustomerInfo();
    when(customerInfo.originalAppUserId).thenReturn("user-12345");
    when(customerInfo.entitlements).thenReturn(entitlements);
    when(
      managers.purchasesWrapper.getCustomerInfo(),
    ).thenAnswer((_) async => customerInfo);

    file = _FakeFile();
    when(managers.ioWrapper.file(any)).thenReturn(file);

    stubSend(EmailSendResult.sent);
  });

  Future<void> pumpPage(
    WidgetTester tester, [
    FeedbackPage page = const FeedbackPage(),
  ]) async {
    await pumpContext(tester, (_) => page);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  IconButton sendButton(WidgetTester tester) =>
      tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.send));

  Future<void> send(WidgetTester tester, {String message = "A message"}) async {
    await enterTextAndSettle(tester, field("Message"), message);
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  VerificationResult verifySend() => verify(
    managers.emailManager.send(
      appName: captureAnyNamed("appName"),
      replyToEmail: captureAnyNamed("replyToEmail"),
      replyToName: captureAnyNamed("replyToName"),
      subject: captureAnyNamed("subject"),
      text: captureAnyNamed("text"),
      userMessage: captureAnyNamed("userMessage"),
      attachments: captureAnyNamed("attachments"),
      isSpamFilterEnabled: captureAnyNamed("isSpamFilterEnabled"),
    ),
  );

  Future<List<dynamic>> sent(WidgetTester tester) async {
    await send(tester);
    return verifySend().captured;
  }

  testWidgets("Saved name and email are filled in", (tester) async {
    await pumpPage(tester);
    expect(find.text("Name"), findsNWidgets(2));
    expect(find.text("a@b.com"), findsOneWidget);
  });

  testWidgets("Title defaults to Send Feedback", (tester) async {
    await pumpPage(tester);
    expect(find.text("Send Feedback"), findsOneWidget);
  });

  testWidgets("Title can be replaced", (tester) async {
    await pumpPage(tester, const FeedbackPage(title: "Import Error"));
    expect(find.text("Import Error"), findsOneWidget);
  });

  testWidgets("Leading widget is shown", (tester) async {
    await pumpPage(tester, const FeedbackPage(leading: Text("Leading")));
    expect(find.text("Leading"), findsOneWidget);
  });

  testWidgets("Width is restricted when maxWidth is set", (tester) async {
    await pumpPage(tester, const FeedbackPage(maxWidth: 560));
    expect(find.byType(RestrictedWidth), findsOneWidget);
  });

  testWidgets("Width is not restricted by default", (tester) async {
    await pumpPage(tester);
    expect(find.byType(RestrictedWidth), findsNothing);
  });

  testWidgets("No errors are shown when the page opens", (tester) async {
    when(managers.contactInfoManager.email).thenReturn(null);
    await pumpPage(tester);
    expect(find.text("Required"), findsNothing);
  });

  testWidgets("Send is disabled without a message", (tester) async {
    await pumpPage(tester);
    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets("Send is disabled with an invalid email", (tester) async {
    await pumpPage(tester);
    await enterTextAndSettle(tester, field("Message"), "A message");
    await enterTextAndSettle(tester, field("Email"), "bad");
    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets("Send doesn't require a message for errors", (tester) async {
    await pumpPage(tester, const FeedbackPage(error: "Failed"));
    expect(sendButton(tester).onPressed, isNotNull);
  });

  testWidgets("Warning is shown for errors", (tester) async {
    await pumpPage(
      tester,
      const FeedbackPage(error: "Failed", warningMessage: "Careful"),
    );
    expect(find.text("Careful"), findsOneWidget);
  });

  testWidgets("Warning is hidden without an error", (tester) async {
    await pumpPage(tester, const FeedbackPage(warningMessage: "Careful"));
    expect(find.text("Careful"), findsNothing);
  });

  testWidgets("Feedback types are shown", (tester) async {
    await pumpPage(tester);
    expect(find.text("Suggestion"), findsOneWidget);
    expect(find.text("Feedback"), findsOneWidget);
    expect(find.text("Bug"), findsOneWidget);
  });

  testWidgets("Feedback types are hidden for errors", (tester) async {
    await pumpPage(tester, const FeedbackPage(error: "Failed"));
    expect(find.text("Suggestion"), findsNothing);
  });

  testWidgets("Picked type is used as the subject", (tester) async {
    await pumpPage(tester);
    await tapAndSettle(tester, find.text("Suggestion"));
    expect((await sent(tester))[3], "Suggestion");
  });

  testWidgets("Subject defaults to Bug", (tester) async {
    await pumpPage(tester);
    expect((await sent(tester))[3], "Bug");
  });

  testWidgets("Data checkbox is hidden without files", (tester) async {
    await pumpPage(tester);
    expect(find.byType(CheckboxInput), findsNothing);
  });

  testWidgets("Database is attached by default", (tester) async {
    await pumpPage(tester, const FeedbackPage(databasePath: "/a/test.db"));
    var attachments = (await sent(tester))[6] as List<EmailAttachment>;
    expect(attachments.single.filename, startsWith("TestApp-12345-"));
    expect(attachments.single.base64Content, "AQID");
  });

  testWidgets("Database is not attached when unchecked", (tester) async {
    await pumpPage(tester, const FeedbackPage(databasePath: "/a/test.db"));
    await tapAndSettle(tester, find.byType(Checkbox));
    expect((await sent(tester))[6], isEmpty);
  });

  testWidgets("Other file is attached with its own name", (tester) async {
    await pumpPage(tester, const FeedbackPage(attachmentPath: "/a/b.dat"));
    var attachments = (await sent(tester))[6] as List<EmailAttachment>;
    expect(attachments.single.filename, "b.dat");
  });

  testWidgets("Unreadable file is left out", (tester) async {
    file.throws = true;
    await pumpPage(tester, const FeedbackPage(databasePath: "/a/test.db"));
    expect((await sent(tester))[6], isEmpty);
  });

  testWidgets("Short user ID is used whole in the filename", (tester) async {
    when(customerInfo.originalAppUserId).thenReturn("abc");
    await pumpPage(tester, const FeedbackPage(databasePath: "/a/test.db"));
    var attachments = (await sent(tester))[6] as List<EmailAttachment>;
    expect(attachments.single.filename, startsWith("TestApp-abc-"));
  });

  testWidgets("Email includes app, device, and user details", (tester) async {
    await pumpPage(tester);
    var text = (await sent(tester))[4] as String;
    expect(text, contains("App version: 1.2.3"));
    expect(text, contains("OS version: iOS System (17.0.0)"));
    expect(text, contains("Device: iPhone Name"));
    expect(text, contains("Device ID: Vendor ID"));
    expect(text, contains("RevenueCat ID: user-12345"));
    expect(text, contains("User Type: Free"));
    expect(text, contains("Feedback type: Bug"));
    expect(text, contains("Error: N/A"));
    expect(text, contains("Name: Name"));
    expect(text, contains("Email: a@b.com"));
    expect(text, contains("Message: A message"));
  });

  testWidgets("Email includes Android details", (tester) async {
    managers.stubAndroidDeviceInfo();
    await pumpPage(tester);
    var text = (await sent(tester))[4] as String;
    expect(text, contains("OS version: Android (33)"));
    expect(text, contains("Device ID: ABCD1234"));
  });

  testWidgets("Email uses Unknown on other platforms", (tester) async {
    when(managers.ioWrapper.isIOS).thenReturn(false);
    when(managers.ioWrapper.isAndroid).thenReturn(false);
    await pumpPage(tester);
    var text = (await sent(tester))[4] as String;
    expect(text, contains("OS version: Unknown"));
  });

  testWidgets("Email lists active entitlements", (tester) async {
    when(entitlements.active).thenReturn({"pro": MockEntitlementInfo()});
    await pumpPage(tester);
    expect((await sent(tester))[4], contains("User Type: pro"));
  });

  testWidgets("Email is sent when customer info fails", (tester) async {
    when(
      managers.purchasesWrapper.getCustomerInfo(),
    ).thenAnswer((_) => Future.error(Exception("Failed")));
    await pumpPage(tester);
    expect((await sent(tester))[4], contains("RevenueCat ID: Unknown"));
  });

  testWidgets("Errors include details and skip the filter", (tester) async {
    await pumpPage(
      tester,
      const FeedbackPage(error: "Failed", errorDetails: "Details"),
    );
    var captured = await sent(tester);
    expect(captured[4], contains("Error: Failed\nError Details: Details"));
    expect(captured[7], isFalse);
  });

  testWidgets("Spam filter is used without an error", (tester) async {
    await pumpPage(tester);
    expect((await sent(tester))[7], isTrue);
  });

  testWidgets("Offline shows a message and doesn't send", (tester) async {
    when(
      managers.connectionWrapper.hasInternetAccess(uris: anyNamed("uris")),
    ).thenAnswer((_) async => false);
    await pumpPage(tester);
    await send(tester);
    expect(find.textContaining("No internet connection"), findsOneWidget);
    expect(find.byIcon(Icons.send), findsOneWidget);
  });

  testWidgets("Loading is shown while sending", (tester) async {
    var completer = Completer<bool>();
    when(
      managers.connectionWrapper.hasInternetAccess(uris: anyNamed("uris")),
    ).thenAnswer((_) => completer.future);
    await pumpPage(tester);
    await enterTextAndSettle(tester, field("Message"), "A message");
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump();
    expect(find.byType(Loading), findsOneWidget);
  });

  testWidgets("Failure shows an error and saves nothing", (tester) async {
    stubSend(EmailSendResult.failed);
    await pumpPage(tester);
    await send(tester);
    expect(find.textContaining("email help@test.com"), findsOneWidget);
    verifyNever(managers.contactInfoManager.setName(any));
  });

  testWidgets("Rate limit shows a dialog", (tester) async {
    stubSend(EmailSendResult.rateLimited);
    await pumpPage(tester);
    await send(tester);
    expect(find.text("Please Wait"), findsOneWidget);
    verifyNever(managers.contactInfoManager.setName(any));
  });

  testWidgets("Sending saves contact info and confirms", (tester) async {
    await pumpPage(tester);
    await send(tester);
    expect(find.text("Sent"), findsOneWidget);
    verify(managers.contactInfoManager.setName("Name")).called(1);
    verify(managers.contactInfoManager.setEmail("a@b.com")).called(1);
  });

  testWidgets("Confirmation closes the page", (tester) async {
    await pumpContext(
      tester,
      (context) => TextButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const FeedbackPage())),
        child: const Text("Open"),
      ),
    );
    await tapAndSettle(tester, find.text("Open"));
    await send(tester);
    await tapAndSettle(tester, find.text("OK"));
    expect(find.byType(FeedbackPage), findsNothing);
  });

  testWidgets("Button callbacks are wrapped", (tester) async {
    var count = 0;
    await pumpPage(
      tester,
      FeedbackPage(
        wrapOnPressed: (callback) => () {
          count++;
          callback();
        },
      ),
    );
    await send(tester);
    await tapAndSettle(tester, find.text("OK"));
    expect(count, 2);
  });
}

class _FakeFile extends Fake implements File {
  var throws = false;

  @override
  Future<Uint8List> readAsBytes() async {
    if (throws) {
      throw const FileSystemException("Failed");
    }
    return Uint8List.fromList([1, 2, 3]);
  }
}
