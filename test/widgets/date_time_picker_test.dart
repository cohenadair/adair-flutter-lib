import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/widgets/date_time_picker.dart';
import 'package:adair_flutter_lib/widgets/enabled_opacity.dart';
import 'package:adair_flutter_lib/widgets/input_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart';

import '../test_utils/finder.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/testable.dart';
import '../test_utils/widget.dart';

void main() {
  late DateTimeInputController controller;

  setUp(() {
    StubbedManagers.create().stubCurrentTime(DateTime(2020, 1, 15, 13, 45));
    controller = DateTimeInputController();
  });

  Future<void> pumpDatePicker(
    WidgetTester tester, {
    bool enabled = true,
    DateTime? lastDate,
    void Function(TZDateTime)? onChange,
  }) async {
    await pumpContext(
      tester,
      (_) => DatePicker(
        label: "Date",
        controller: controller,
        enabled: enabled,
        lastDate: lastDate,
        onChange: onChange,
      ),
    );
  }

  Future<void> pumpTimePicker(
    WidgetTester tester, {
    bool enabled = true,
    void Function(TimeOfDay)? onChange,
  }) async {
    await pumpContext(
      tester,
      (_) => TimePicker(
        label: "Time",
        controller: controller,
        enabled: enabled,
        onChange: onChange,
      ),
    );
  }

  Future<void> pumpDateTimePicker(WidgetTester tester, {Widget? helper}) async {
    await pumpContext(
      tester,
      (_) => DateTimePicker(
        datePicker: DatePicker(label: "Date", controller: controller),
        timePicker: TimePicker(label: "Time", controller: controller),
        helper: helper,
      ),
    );
  }

  testWidgets("DateTimePicker shows helper aligned with the date", (
    tester,
  ) async {
    await pumpDateTimePicker(tester, helper: const Text("Help"));

    expect(
      tester.getTopLeft(find.text("Help")).dx,
      tester.getTopLeft(find.byType(DatePicker)).dx,
    );
  });

  testWidgets("DateTimePicker without a helper shows both pickers", (
    tester,
  ) async {
    await pumpDateTimePicker(tester);

    expect(find.byType(DatePicker), findsOneWidget);
    expect(find.byType(TimePicker), findsOneWidget);
    expect(find.text("Help"), findsNothing);
  });

  testWidgets("DatePicker is empty without a date", (tester) async {
    await pumpDatePicker(tester);
    expect(find.text("Jan 15, 2020"), findsNothing);

    await tapAndSettle(tester, find.byType(DatePicker));
    await tapAndSettle(tester, find.text("OK"));

    // Defaults to the current date.
    expect(find.text("Jan 15, 2020"), findsOneWidget);
    expect(controller.date, TimeManager.get.dateTimeFromValues(2020, 1, 15));
  });

  testWidgets("DatePicker updates the controller", (tester) async {
    controller.value = TimeManager.get.dateTimeFromValues(2020, 1, 25, 9, 30);
    TZDateTime? changed;
    await pumpDatePicker(tester, onChange: (date) => changed = date);

    await tapAndSettle(tester, find.byType(DatePicker));
    await tapAndSettle(tester, find.text("26"));
    await tapAndSettle(tester, find.text("OK"));

    expect(find.text("Jan 26, 2020"), findsOneWidget);
    expect(changed, TimeManager.get.dateTimeFromValues(2020, 1, 26));
    expect(
      controller.value,
      TimeManager.get.dateTimeFromValues(2020, 1, 26, 9, 30),
    );
  });

  testWidgets("DatePicker keeps the controller's time zone", (tester) async {
    final chicago = getLocation("America/Chicago");
    controller.value = TZDateTime(chicago, 2020, 1, 25, 23, 30);
    await pumpDatePicker(tester);

    await tapAndSettle(tester, find.byType(DatePicker));
    await tapAndSettle(tester, find.text("26"));
    await tapAndSettle(tester, find.text("OK"));

    expect(controller.value, TZDateTime(chicago, 2020, 1, 26, 23, 30));
    expect(controller.value!.location, chicago);
  });

  testWidgets("DatePicker cancelled changes nothing", (tester) async {
    controller.value = TimeManager.get.dateTimeFromValues(2020, 1, 25);
    var changed = false;
    await pumpDatePicker(tester, onChange: (_) => changed = true);

    await tapAndSettle(tester, find.byType(DatePicker));
    await tapAndSettle(tester, find.text("CANCEL"));

    expect(changed, isFalse);
    expect(controller.value, TimeManager.get.dateTimeFromValues(2020, 1, 25));
  });

  testWidgets("DatePicker allows future dates by default", (tester) async {
    await pumpDatePicker(tester);

    await tapAndSettle(tester, find.byType(DatePicker));
    await tapAndSettle(tester, find.text("20"));
    await tapAndSettle(tester, find.text("OK"));

    expect(find.text("Jan 20, 2020"), findsOneWidget);
  });

  testWidgets("DatePicker doesn't allow dates after lastDate", (tester) async {
    await pumpDatePicker(tester, lastDate: DateTime(2020, 1, 15));

    await tapAndSettle(tester, find.byType(DatePicker));
    await tapAndSettle(tester, find.text("20"));
    await tapAndSettle(tester, find.text("OK"));

    expect(find.text("Jan 15, 2020"), findsOneWidget);
  });

  testWidgets("DatePicker disabled is greyed out and doesn't open", (
    tester,
  ) async {
    controller.value = TimeManager.get.dateTimeFromValues(2020, 1, 25);
    await pumpDatePicker(tester, enabled: false);

    final text = find.text("Jan 25, 2020");
    expect(
      tester.widget<Text>(text).style!.color,
      isSameColorAs(Theme.of(tester.element(text)).disabledColor),
    );
    expect(findFirst<EnabledOpacity>(tester).isEnabled, isFalse);

    await tapAndSettle(tester, find.byType(DatePicker));
    expect(find.text("OK"), findsNothing);
  });

  testWidgets("TimePicker is empty without a time", (tester) async {
    await pumpTimePicker(tester);
    expect(find.text("1:45 PM"), findsNothing);

    await tapAndSettle(tester, find.byType(TimePicker));
    await tapAndSettle(tester, find.text("OK"));

    // Defaults to the current time.
    expect(find.text("1:45 PM"), findsOneWidget);
    expect(controller.time, const TimeOfDay(hour: 13, minute: 45));
  });

  testWidgets("TimePicker updates the controller", (tester) async {
    controller.time = const TimeOfDay(hour: 5, minute: 20);
    TimeOfDay? changed;
    await pumpTimePicker(tester, onChange: (time) => changed = time);

    await tapAndSettle(tester, find.byType(TimePicker));
    await pickTimeAndSettle(
      tester,
      oldHour: "5",
      oldMinute: "20",
      newHour: "6",
      newMinute: "50",
    );

    expect(find.text("6:50 AM"), findsOneWidget);
    expect(changed, const TimeOfDay(hour: 6, minute: 50));
    expect(controller.time, const TimeOfDay(hour: 6, minute: 50));
  });

  testWidgets("TimePicker cancelled changes nothing", (tester) async {
    controller.time = const TimeOfDay(hour: 5, minute: 20);
    var changed = false;
    await pumpTimePicker(tester, onChange: (_) => changed = true);

    await tapAndSettle(tester, find.byType(TimePicker));
    await tapAndSettle(tester, find.text("CANCEL"));

    expect(changed, isFalse);
    expect(controller.time, const TimeOfDay(hour: 5, minute: 20));
  });

  testWidgets("TimePicker disabled doesn't open", (tester) async {
    await pumpTimePicker(tester, enabled: false);

    await tapAndSettle(tester, find.byType(TimePicker));
    expect(find.text("OK"), findsNothing);
  });

  testWidgets("Validation errors are shown", (tester) async {
    final formKey = GlobalKey<FormState>();
    await pumpContext(
      tester,
      (_) => Form(
        key: formKey,
        child: DateTimePicker(
          datePicker: DatePicker(
            label: "Date",
            controller: controller,
            validator: (_) => "Bad date",
          ),
          timePicker: TimePicker(
            label: "Time",
            controller: controller,
            validator: (_) => "Bad time",
          ),
        ),
      ),
    );

    formKey.currentState!.validate();
    await tester.pumpAndSettle();

    expect(find.text("Bad date"), findsOneWidget);
    expect(find.text("Bad time"), findsOneWidget);
  });
}
