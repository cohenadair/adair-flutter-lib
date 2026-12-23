import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/res/theme.dart';
import 'package:adair_flutter_lib/widgets/right_chevron_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils/finder.dart';
import '../test_utils/testable.dart';

void main() {
  setUp(() {
    AdairFlutterLibAppConfig.reset();
    AdairFlutterLibAppConfig.get.init(appName: "Test App");
  });

  testWidgets("Renders a grey chevron", (tester) async {
    final context = await pumpContext(tester, (_) => RightChevronIcon());
    final icon = findFirst<Icon>(tester);
    expect(icon.icon, Icons.chevron_right);
    expect(icon.color, context.colorGreyAccent);
  });
}
