import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/utils/store.dart';
import 'package:adair_flutter_lib/widgets/button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/testable.dart';
import '../test_utils/widget.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers.create();
  });

  Future<void> pumpAndTap(WidgetTester tester) async {
    await pumpContext(
      tester,
      (_) => Scaffold(
        body: Builder(
          builder: (context) =>
              Button(text: "Rate", onPressed: () => openStoreListing(context)),
        ),
      ),
    );
    await tapAndSettle(tester, find.byType(Button));
  }

  testWidgets("Opens the listing for the app's App Store ID", (tester) async {
    when(
      managers.inAppReviewWrapper.openStoreListing(
        appStoreId: anyNamed("appStoreId"),
      ),
    ).thenAnswer((_) => Future.value());

    await pumpAndTap(tester);

    verify(
      managers.inAppReviewWrapper.openStoreListing(appStoreId: "123456789"),
    ).called(1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets("Shows an error when the store can't be opened", (tester) async {
    when(
      managers.inAppReviewWrapper.openStoreListing(
        appStoreId: anyNamed("appStoreId"),
      ),
    ).thenThrow(PlatformException(code: "error"));

    await pumpAndTap(tester);

    expect(find.text(L10n.get.lib.rateAppError), findsOneWidget);
  });
}
