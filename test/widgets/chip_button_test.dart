import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/widgets/chip_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils/finder.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/testable.dart';

void main() {
  setUp(() async {
    await StubbedManagers.create();
  });

  testWidgets("Enabled", (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      Testable(
        (_) => ChipButton(label: "Test", onPressed: () => pressed = true),
      ),
    );
    await tester.tap(find.byType(ChipButton));
    expect(pressed, isTrue);
  });

  testWidgets("Without icon", (tester) async {
    await tester.pumpWidget(
      Testable((_) => ChipButton(label: "Test", onPressed: () => {})),
    );
    var chip = findFirst<ActionChip>(tester);
    expect(chip.avatar, isNull);
  });

  testWidgets("With icon", (tester) async {
    await tester.pumpWidget(
      Testable(
        (_) => ChipButton(label: "Test", icon: Icons.add, onPressed: () => {}),
      ),
    );
    var chip = findFirst<ActionChip>(tester);
    expect(chip.avatar, isNotNull);
  });

  testWidgets("Uses default app theme color when backgroundColor is null", (
    tester,
  ) async {
    await tester.pumpWidget(
      Testable((_) => ChipButton(label: "Test", onPressed: () => {})),
    );
    expect(
      findFirst<ActionChip>(tester).backgroundColor,
      AdairFlutterLibAppConfig.get.colorAppTheme,
    );
  });

  testWidgets("Uses provided backgroundColor", (tester) async {
    await pumpContext(
      tester,
      (_) => ChipButton(
        label: "Test",
        backgroundColor: Colors.red,
        onPressed: () => {},
      ),
    );
    expect(findFirst<ActionChip>(tester).backgroundColor, Colors.red);
  });
}
