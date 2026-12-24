import 'package:fixnum/fixnum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart';

import '../managers/time_manager.dart';
import '../model/gen/adair_flutter_lib.pb.dart';
import 'date_range.dart';

/// Shows a dialog for picking the start and end days of a custom [DateRange],
/// starting with those of [initialValue]. The returned range includes the
/// entire end day, even if that day isn't over yet, and is in the current time
/// zone. Returns null if the dialog is cancelled.
Future<DateRange?> showCustomDateRangePicker(
  BuildContext context, {
  required DateRange initialValue,
  DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
}) async {
  final now = TimeManager.get.currentDateTime;
  final today = DateUtils.dateOnly(now);

  // showDateRangePicker doesn't allow an initial range after its last date,
  // which can happen if the range was picked in a time zone ahead of this one.
  DateTime notAfterToday(DateTime date) {
    final day = DateUtils.dateOnly(date);
    return day.isAfter(today) ? today : day;
  }

  final picked = await showDateRangePicker(
    context: context,
    initialDateRange: DateTimeRange(
      start: notAfterToday(initialValue.startDate),
      end: notAfterToday(initialValue.endDate),
    ),
    firstDate: TimeManager.get.dateTime(0),
    lastDate: now,
    currentDate: now,
    initialEntryMode: initialEntryMode,
  );

  if (picked == null) {
    return null;
  }

  final location = TimeManager.get.currentLocation;
  final start = picked.start;
  final end = picked.end;

  return DateRange(
    period: DateRange_Period.custom,
    startTimestamp: Int64(
      TZDateTime(
        location.value,
        start.year,
        start.month,
        start.day,
      ).millisecondsSinceEpoch,
    ),
    // The last millisecond of the end day.
    endTimestamp: Int64(
      TZDateTime(
            location.value,
            end.year,
            end.month,
            end.day + 1,
          ).millisecondsSinceEpoch -
          1,
    ),
    timeZone: location.name,
  );
}
