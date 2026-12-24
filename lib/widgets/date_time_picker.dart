import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';
import 'package:timezone/timezone.dart';

import '../l10n/l10n.dart';
import '../managers/time_manager.dart';
import '../res/dimen.dart';
import '../utils/date_format.dart';
import '../utils/date_time.dart';
import 'enabled_opacity.dart';
import 'input_controller.dart';

/// A container for separate date and time pickers. Renders a horizontal [Flex]
/// widget with a 3:2 ratio for [DatePicker] and [TimePicker] respectively.
class DateTimePicker extends StatelessWidget {
  static const _dateFlex = 3;
  static const _timeFlex = 2;

  final DatePicker datePicker;
  final TimePicker timePicker;
  final Widget? helper;

  const DateTimePicker({
    super.key,
    required this.datePicker,
    required this.timePicker,
    this.helper,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flex(
          crossAxisAlignment: CrossAxisAlignment.start,
          direction: Axis.horizontal,
          children: [_buildDatePicker(), _buildTimePicker()],
        ),
        _buildHelper(),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Flexible(
      flex: _dateFlex,
      child: SafeArea(
        right: false,
        bottom: false,
        child: Padding(padding: insetsHorizontalDefault, child: datePicker),
      ),
    );
  }

  Widget _buildTimePicker() {
    return Flexible(
      flex: _timeFlex,
      child: SafeArea(
        left: false,
        bottom: false,
        child: Padding(padding: insetsRightDefault, child: timePicker),
      ),
    );
  }

  Widget _buildHelper() {
    if (helper == null) {
      return const SizedBox();
    }
    return SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: insetsHorizontalDefault + insetsTopSmall,
        child: helper,
      ),
    );
  }
}

/// A form field for picking the date of a [DateTimeInputController].
class DatePicker extends FormField<TZDateTime> {
  static const _firstYear = 1900;
  static const _lastYear = 3000;

  /// The latest date that can be picked is [lastDate]. If null, any date in the
  /// future can be picked.
  DatePicker({
    super.key,
    required String label,
    required DateTimeInputController controller,
    void Function(TZDateTime)? onChange,
    super.validator,
    super.enabled,
    DateTime? lastDate,
  }) : assert(isNotEmpty(label)),
       super(
         initialValue: controller.date,
         builder: (state) {
           final date = controller.date;
           return _Picker(
             label: label,
             value: date == null
                 ? null
                 : DateFormats.localized(
                     L10n.get.lib.dateFormatMonthDayYear,
                   ).format(date),
             errorText: state.errorText,
             isEnabled: state.widget.enabled,
             onTap: () async {
               final picked = await showDatePicker(
                 context: state.context,
                 initialDate:
                     controller.date ?? TimeManager.get.currentDateTime,
                 // Required by showDatePicker, but essentially lets the user
                 // pick any date in the past.
                 firstDate: DateTime(_firstYear),
                 lastDate: lastDate ?? DateTime(_lastYear),
               );
               if (picked == null) {
                 return;
               }

               // Use the picked calendar day as is, rather than converting it,
               // so the controller stays in its own time zone.
               final newValue = TZDateTime(
                 controller.date?.location ??
                     TimeManager.get.currentLocation.value,
                 picked.year,
                 picked.month,
                 picked.day,
               );
               controller.date = newValue;
               state.didChange(newValue);
               onChange?.call(newValue);
             },
           );
         },
       );
}

/// A form field for picking the time of a [DateTimeInputController].
class TimePicker extends FormField<TimeOfDay> {
  TimePicker({
    super.key,
    required String label,
    required DateTimeInputController controller,
    void Function(TimeOfDay)? onChange,
    super.validator,
    super.enabled,
    EdgeInsets padding = insetsZero,
  }) : assert(isNotEmpty(label)),
       super(
         initialValue: controller.time,
         builder: (state) {
           final time = controller.time;
           return _Picker(
             label: label,
             value: time == null ? null : formatTimeOfDay(state.context, time),
             errorText: state.errorText,
             isEnabled: state.widget.enabled,
             padding: padding,
             onTap: () async {
               final picked = await showTimePicker(
                 context: state.context,
                 initialTime: controller.time ?? TimeManager.get.currentTime,
               );
               if (picked == null) {
                 return;
               }
               controller.time = picked;
               state.didChange(picked);
               onChange?.call(picked);
             },
           );
         },
       );
}

class _Picker extends StatelessWidget {
  static const _errorMaxLines = 2;

  final String label;

  /// The formatted value to show, or null if nothing has been picked.
  final String? value;

  final String? errorText;
  final bool isEnabled;
  final EdgeInsets padding;
  final VoidCallback onTap;

  const _Picker({
    required this.label,
    required this.value,
    required this.errorText,
    required this.isEnabled,
    this.padding = insetsZero,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isEnabled ? onTap : null,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: padding,
          child: InputDecorator(
            decoration: InputDecoration(
              enabled: isEnabled,
              labelText: label,
              errorText: errorText,
              errorMaxLines: _errorMaxLines,
            ),
            child: Row(
              children: [
                Expanded(child: _buildValue(context)),
                EnabledOpacity(
                  isEnabled: isEnabled,
                  child: const Icon(Icons.arrow_drop_down),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildValue(BuildContext context) {
    if (value == null) {
      return const SizedBox();
    }
    return Text(
      value!,
      style: isEnabled
          ? null
          : TextStyle(color: Theme.of(context).disabledColor),
    );
  }
}
