import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/widgets/input_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils/stubbed_managers.dart';

void main() {
  setUp(() {
    StubbedManagers.create(); // For TimeManager.
  });

  test("DateTimeInputController null input", () {
    final controller = DateTimeInputController(value: null);
    expect(controller.date, isNull);
    expect(controller.time, isNull);
    expect(controller.isMidnight, isFalse);
    expect(controller.value, isNull);
    expect(controller.hasValue, isFalse);
  });

  test("DateTimeInputController non-null input", () {
    final controller = DateTimeInputController(
      value: TimeManager.get.dateTimeFromValues(2020, 1, 15, 15, 30),
    );
    expect(
      controller.value,
      TimeManager.get.dateTimeFromValues(2020, 1, 15, 15, 30),
    );
  });

  test("DateTimeInputController set to non-null", () {
    final controller = DateTimeInputController();
    final value = TimeManager.get.dateTimeFromValues(2020, 1, 15, 15, 30);
    controller.value = value;
    expect(controller.timestamp, value.millisecondsSinceEpoch);
  });

  test("DateTimeInputController set to null", () {
    final controller = DateTimeInputController();
    controller.value = null;
    expect(controller.value, isNull);
  });

  test("DateTimeInputController set time zone with a null date", () {
    final controller = DateTimeInputController();
    controller.timeZone = "America/New_York";
    expect(controller.value, isNull);
  });

  test("DateTimeInputController set time zone with a non-null date", () {
    final controller = DateTimeInputController(
      value: TimeManager.get.dateTimeFromValues(2020, 1, 15, 15, 30),
    );
    expect(controller.value!.location.name, TimeManager.get.currentTimeZone);
    controller.timeZone = "America/Chicago";
    expect(controller.value!.location.name, "America/Chicago");
  });

  test("DateTimeInputController listeners are notified of all changes", () {
    final controller = DateTimeInputController();
    var count = 0;
    controller.addListener(() => count++);

    // Setting both parts at once only notifies once.
    controller.value = TimeManager.get.dateTimeFromValues(2020, 1, 15, 15, 30);
    expect(count, 1);

    controller.date = TimeManager.get.dateTimeFromValues(2020, 1, 16);
    expect(count, 2);

    controller.time = const TimeOfDay(hour: 5, minute: 10);
    expect(count, 3);

    controller.timeZone = "America/Chicago";
    expect(count, 4);

    controller.clear();
    expect(count, 5);
    expect(controller.date, isNull);
    expect(controller.time, isNull);
  });

  test(
    "DateTimeInputController listeners are not notified when nothing changed",
    () {
      final controller = DateTimeInputController(
        value: TimeManager.get.dateTimeFromValues(2020, 1, 15, 15, 30),
      );
      var count = 0;
      controller.addListener(() => count++);

      controller.value = TimeManager.get.dateTimeFromValues(
        2020,
        1,
        15,
        15,
        30,
      );
      controller.time = const TimeOfDay(hour: 15, minute: 30);
      expect(count, 0);
    },
  );

  test("DateTimeInputController isMidnight returns true", () {
    final controller = DateTimeInputController(
      value: TimeManager.get.dateTimeFromValues(2020, 1, 15, 0, 0),
    );
    expect(controller.isMidnight, isTrue);
  });

  test("DateTimeInputController isMidnight returns false", () {
    final controller = DateTimeInputController(
      value: TimeManager.get.dateTimeFromValues(2020, 1, 15, 0, 30),
    );
    expect(controller.isMidnight, isFalse);
  });

  test("CurrentDateTimeInputController always returns non-null values", () {
    final controller = CurrentDateTimeInputController();
    expect(controller.date, isNotNull);
    expect(controller.time, isNotNull);
    expect(controller.value, isNotNull);
    expect(controller.timestamp, isNotNull);
  });
}
