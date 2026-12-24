import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/model/gen/adair_flutter_lib.pb.dart';
import 'package:adair_flutter_lib/utils/custom_date_range.dart';
import 'package:adair_flutter_lib/utils/date_range.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/testable.dart';
import '../test_utils/widget.dart';

void main() {
  late StubbedManagers managers;
  DateRange? picked;

  setUp(() {
    managers = StubbedManagers.create();
    managers.stubCurrentTime(
      TZDateTime(getLocation("America/New_York"), 2020, 1, 15, 12),
    );
    picked = null;
  });

  Future<void> open(
    WidgetTester tester, {
    DateRange? initialValue,
    DatePickerEntryMode mode = DatePickerEntryMode.calendar,
  }) async {
    await pumpContext(
      tester,
      (context) => TextButton(
        onPressed: () async => picked = await showCustomDateRangePicker(
          context,
          initialValue:
              initialValue ?? DateRange(period: DateRange_Period.custom),
          initialEntryMode: mode,
        ),
        child: const Text("Open"),
      ),
    );
    await tapAndSettle(tester, find.text("Open"));
  }

  Future<void> enterRange(WidgetTester tester, String start, String end) async {
    await enterTextFieldAndSettle(tester, "Start Date", start);
    await enterTextFieldAndSettle(tester, "End Date", end);
    await tapAndSettle(tester, find.text("OK"));
  }

  testWidgets("Range includes all of the end day", (tester) async {
    await open(tester);
    await tapAndSettle(tester, find.text("3").first);
    await tapAndSettle(tester, find.text("10").first);
    await tapAndSettle(tester, find.text("SAVE"));

    expect(picked!.period, DateRange_Period.custom);
    expect(picked!.timeZone, "America/New_York");
    expect(picked!.startDate, TimeManager.get.dateTimeFromValues(2020, 1, 3));
    expect(
      picked!.endDate,
      TimeManager.get.dateTimeFromValues(2020, 1, 10, 23, 59, 59, 999),
    );
  });

  testWidgets("Range ending today includes all of today", (tester) async {
    await open(tester, mode: DatePickerEntryMode.input);
    await enterRange(tester, "01/02/2020", "01/15/2020");

    expect(
      picked!.endDate,
      TimeManager.get.dateTimeFromValues(2020, 1, 15, 23, 59, 59, 999),
    );
  });

  testWidgets("Range ending when clocks change includes only that day", (
    tester,
  ) async {
    await open(tester, mode: DatePickerEntryMode.input);
    // Clocks went back an hour on this day, so it's 25 hours long.
    await enterRange(tester, "11/03/2019", "11/03/2019");

    expect(
      picked!.endDate,
      TimeManager.get.dateTimeFromValues(2019, 11, 3, 23, 59, 59, 999),
    );
  });

  testWidgets("Cancelling returns null", (tester) async {
    await open(tester, mode: DatePickerEntryMode.input);
    await tapAndSettle(tester, find.text("CANCEL"));

    expect(picked, isNull);
    expect(find.text("CANCEL"), findsNothing);
  });

  testWidgets("Initial range after today opens on today", (tester) async {
    // Picked in Tokyo, where it's already the 16th.
    final tokyo = getLocation("Asia/Tokyo");
    await open(
      tester,
      mode: DatePickerEntryMode.input,
      initialValue: DateRange(
        period: DateRange_Period.custom,
        startTimestamp: Int64(
          TZDateTime(tokyo, 2020, 1, 16).millisecondsSinceEpoch,
        ),
        endTimestamp: Int64(
          TZDateTime(tokyo, 2020, 1, 17).millisecondsSinceEpoch - 1,
        ),
        timeZone: tokyo.name,
      ),
    );

    expect(tester.takeException(), isNull);
    await tapAndSettle(tester, find.text("OK"));
    expect(picked!.startDate, TimeManager.get.dateTimeFromValues(2020, 1, 15));
    expect(
      picked!.endDate,
      TimeManager.get.dateTimeFromValues(2020, 1, 15, 23, 59, 59, 999),
    );
  });
}
