import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/utils/date_time.dart';
import 'package:adair_flutter_lib/utils/number.dart';
import 'package:adair_flutter_lib/utils/validator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';
import 'package:timezone/timezone.dart';

/// A class for storing a value of an input widget, such as a text field or
/// check box.
class InputController<T> extends ValueNotifier<T?> {
  /// The current error message for the [InputController], if there is one.
  String? error;

  InputController({T? value}) : super(value);

  bool get hasValue => value != null;

  void clear() {
    value = null;
  }
}

class TextInputController extends InputController<String> {
  final TextEditingController editingController;
  Validator? validator;

  TextInputController({
    TextEditingController? editingController,
    this.validator,
  }) : editingController = editingController ?? TextEditingController(),
       super();

  TextInputController.name() : this(validator: NameValidator());

  @override
  String? get value {
    var text = editingController.text.trim();
    if (isEmpty(text)) {
      return null;
    }
    return text;
  }

  @override
  set value(String? value) =>
      editingController.text = isEmpty(value) ? "" : value!.trim();

  @override
  void dispose() {
    editingController.dispose();
    super.dispose();
  }

  @override
  void clear() {
    editingController.clear();
  }

  void clearText() {
    editingController.value = const TextEditingValue(text: "");
  }

  bool isValid(BuildContext context) =>
      isEmpty(validator?.run(context, value)?.call(context));

  /// Validates the controller's input immediately. This should only be called
  /// in special cases where an input field's validity depends on another input
  /// field's value.
  ///
  /// In most cases, input fields are automatically validated when input
  /// changes.
  ///
  /// This method should be called within a [setState] call.
  void validate(BuildContext context) {
    error = validator?.run(context, value)?.call(context);
  }
}

class NumberInputController extends TextInputController {
  NumberInputController({
    TextEditingController? editingController,
    Validator? validator,
  }) : super(
         editingController: editingController ?? TextEditingController(),
         validator: validator ?? DoubleValidator(),
       );

  bool get hasDoubleValue => doubleValue != null;

  double? get doubleValue => value == null ? null : tryParseDouble(value!);

  set doubleValue(double? value) => super.value = value?.toString();

  bool get hasIntValue => intValue != null;

  int? get intValue => value == null ? null : int.tryParse(value!);

  set intValue(int? value) => super.value = value?.toString();
}

class EmailInputController extends TextInputController {
  EmailInputController({
    TextEditingController? editingController,
    bool required = false,
  }) : super(
         editingController: editingController ?? TextEditingController(),
         validator: EmailValidator(isRequired: required),
       );
}

/// A controller for picking a date and time. Both the [date] and [time] fields
/// default to null. For a controller that defaults to the current date and
/// time, see [CurrentDateTimeInputController].
class DateTimeInputController extends InputController<TZDateTime> {
  TZDateTime? _date;
  TimeOfDay? _time;

  DateTimeInputController({TZDateTime? value}) {
    this.value = value;
  }

  /// The date component of the controller. Defaults to null.
  TZDateTime? get date => _date;

  set date(TZDateTime? date) => _update(date, _time);

  /// The time component of the controller. Defaults to null.
  TimeOfDay? get time => _time;

  set time(TimeOfDay? time) => _update(_date, time);

  /// Sets the time zone of the controller. If [date] is null, this method
  /// does nothing.
  set timeZone(String timeZone) {
    var date = this.date;
    if (date == null) {
      return;
    }
    this.date = dateTimeToDayAccuracy(date, timeZone);
  }

  bool get isMidnight =>
      time == null ? false : (time!.hour == 0 && time!.minute == 0);

  @override
  TZDateTime? get value => combine(date, time);

  @override
  set value(TZDateTime? dateTime) {
    if (dateTime == null) {
      _update(null, null);
    } else {
      _update(
        dateTimeToDayAccuracy(dateTime, dateTime.locationName),
        TimeOfDay.fromDateTime(dateTime),
      );
    }
  }

  @override
  bool get hasValue => value != null;

  int? get timestamp => value?.millisecondsSinceEpoch;

  /// Sets the date and time together, so listeners are notified once.
  void _update(TZDateTime? date, TimeOfDay? time) {
    if (date == _date && time == _time) {
      return;
    }
    _date = date;
    _time = time;
    notifyListeners();
  }
}

/// A [DateTimeInputController] that defaults to the current date and time.
class CurrentDateTimeInputController extends DateTimeInputController {
  CurrentDateTimeInputController()
    : super(value: TimeManager.get.currentDateTime);

  @override
  TZDateTime get date => super.date!;

  @override
  TimeOfDay get time => super.time!;

  @override
  TZDateTime get value => super.value!;

  @override
  int get timestamp => super.timestamp!;
}
