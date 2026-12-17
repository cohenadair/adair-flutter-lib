import 'package:adair_flutter_lib/pages/scroll_page.dart';
import 'package:adair_flutter_lib/widgets/nav_rail_content.dart';
import 'package:adair_flutter_lib/widgets/restricted_width.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils/testable.dart';

void main() {
  testWidgets("Centered content", (tester) async {
    await pumpContext(
      tester,
      (_) => const ScrollPage(centersContent: true, children: [Text("Test")]),
    );

    expect(find.byType(Center), findsOneWidget);
  });

  testWidgets("Not centered content", (tester) async {
    await pumpContext(
      tester,
      (_) => const ScrollPage(children: [Text("Test")]),
    );

    expect(find.byType(Center), findsNothing);
  });

  testWidgets("Includes refresh indicator", (tester) async {
    await pumpContext(
      tester,
      (_) => ScrollPage(
        children: const [Text("Test")],
        onRefresh: () => Future.value(),
      ),
    );

    expect(find.byType(RefreshIndicator), findsOneWidget);
  });

  testWidgets("No refresh indicator", (tester) async {
    await pumpContext(
      tester,
      (_) => const ScrollPage(children: [Text("Test")]),
    );

    expect(find.byType(RefreshIndicator), findsNothing);
  });

  testWidgets("Clips content when showing footer", (tester) async {
    await pumpContext(
      tester,
      (_) => ScrollPage(
        footer: [TextButton(child: const Text("Tap Me"), onPressed: () {})],
        children: const [Text("Test")],
      ),
    );
    expect(
      tester
          .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
          .clipBehavior,
      Clip.hardEdge,
    );
  });

  testWidgets("Clips content with empty footer", (tester) async {
    // Clip.none makes the page's background disappear during a route
    // transition when the page is scrolled away from the top.
    await pumpContext(
      tester,
      (_) => const ScrollPage(footer: [], children: [Text("Test")]),
    );
    expect(
      tester
          .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
          .clipBehavior,
      Clip.hardEdge,
    );
  });

  testWidgets("Null footer buttons with empty input", (tester) async {
    await pumpContext(
      tester,
      (_) => const ScrollPage(footer: [], children: [Text("Test")]),
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).persistentFooterButtons,
      isNull,
    );
  });

  testWidgets("Non-null footer buttons with valid input", (tester) async {
    await pumpContext(
      tester,
      (_) => const ScrollPage(footer: [Text("A")], children: [Text("Test")]),
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).persistentFooterButtons,
      isNotNull,
    );
  });

  testWidgets("Empty footer has always scroll physics", (tester) async {
    await pumpContext(
      tester,
      (_) => const ScrollPage(children: [Text("Test")]),
    );
    expect(
      tester
          .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
          .physics,
      isNotNull,
    );
  });

  testWidgets("Non-empty footer has no scroll physics", (tester) async {
    await pumpContext(
      tester,
      (_) => const ScrollPage(footer: [Text("A")], children: [Text("Test")]),
    );
    expect(
      tester
          .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
          .physics,
      isNull,
    );
  });

  testWidgets("Page width is restricted for web apps", (tester) async {
    await pumpContext(
      tester,
      (_) => ScrollPage(restrictsWidth: true, children: const [Text("Test")]),
    );
    expect(find.byType(RestrictedWidth), findsOneWidget);
  });

  testWidgets("Page width is unrestricted for non-web apps", (tester) async {
    await pumpContext(
      tester,
      (_) => ScrollPage(restrictsWidth: false, children: const [Text("Test")]),
    );
    expect(find.byType(RestrictedWidth), findsNothing);
  });

  testWidgets("Nav rail content wraps in NavRailContent", (tester) async {
    await pumpContext(
      tester,
      (_) => const ScrollPage(
        isNavRailContent: true,
        extendsBodyBehindAppBar: false,
        children: [Text("Test")],
      ),
    );
    expect(find.byType(NavRailContent), findsOneWidget);
  });

  testWidgets("Non-nav rail content has no NavRailContent", (tester) async {
    await pumpContext(
      tester,
      (_) => const ScrollPage(children: [Text("Test")]),
    );
    expect(find.byType(NavRailContent), findsNothing);
  });

  test(
    "Assert fires when isNavRailContent and extendBodyBehindAppBar are both true",
    () {
      expect(
        () => ScrollPage(isNavRailContent: true, extendsBodyBehindAppBar: true),
        throwsAssertionError,
      );
    },
  );
}
