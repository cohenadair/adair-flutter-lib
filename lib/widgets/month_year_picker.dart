import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/res/anim.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/style.dart';
import 'package:adair_flutter_lib/res/theme.dart';
import 'package:adair_flutter_lib/utils/date_format.dart';
import 'package:adair_flutter_lib/utils/dialog.dart';
import 'package:adair_flutter_lib/widgets/min_divider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart';

Future<TZDateTime?> showMonthYearPicker(
  BuildContext context, {
  DateTime? initialDate,
}) {
  return showDialog<TZDateTime>(
    context: context,
    builder: (context) => _MonthYearPicker(initialDate: initialDate),
  );
}

class _MonthYearPicker extends StatefulWidget {
  final DateTime? initialDate;

  const _MonthYearPicker({this.initialDate});

  @override
  State<_MonthYearPicker> createState() => _MonthYearPickerState();
}

class _MonthYearPickerState extends State<_MonthYearPicker> {
  static const _monthHeight = 50.0;
  static const _monthWidth = 65.0;
  static const _monthBorderRadius = 25.0;

  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    var initialDate = widget.initialDate ?? TimeManager.get.currentDateTime;
    _year = initialDate.year;
    _month = initialDate.month;
  }

  Color get _colorAppBarContent =>
      AdairFlutterLibAppConfig.get.colorAppBarContent(context.isDarkTheme);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      clipBehavior: Clip.hardEdge,
      titlePadding: insetsZero,
      contentPadding: insetsZero,
      title: _buildYearPicker(),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [_buildMonthPicker(), const MinDivider()],
      ),
      actions: [
        DialogButton(label: L10n.get.lib.cancel),
        DialogButton(
          label: L10n.get.lib.ok,
          popsOnTap: false,
          onTap: () => Navigator.pop(
            context,
            TimeManager.get.dateTimeToTz(DateTime(_year, _month)),
          ),
        ),
      ],
    );
  }

  Widget _buildYearPicker() {
    return Container(
      color: context.colorApp,
      child: Material(
        color: Colors.transparent,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(() => _year--),
              color: _colorAppBarContent,
            ),
            Expanded(
              child: Padding(
                padding: insetsVerticalDefault,
                child: Text(
                  _year.toString(),
                  textAlign: TextAlign.center,
                  style: styleTitleAlert(
                    context,
                  ).copyWith(color: _colorAppBarContent),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => setState(() => _year++),
              color: _colorAppBarContent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthPicker() {
    return Padding(
      padding: insetsVerticalDefault,
      child: Table(
        children: [
          TableRow(
            children: [
              _buildMonth(DateTime.january),
              _buildMonth(DateTime.february),
              _buildMonth(DateTime.march),
            ],
          ),
          TableRow(
            children: [
              _buildMonth(DateTime.april),
              _buildMonth(DateTime.may),
              _buildMonth(DateTime.june),
            ],
          ),
          TableRow(
            children: [
              _buildMonth(DateTime.july),
              _buildMonth(DateTime.august),
              _buildMonth(DateTime.september),
            ],
          ),
          TableRow(
            children: [
              _buildMonth(DateTime.october),
              _buildMonth(DateTime.november),
              _buildMonth(DateTime.december),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonth(int month) {
    var isSelected = _month == month;
    VoidCallback? onTap;
    if (!isSelected) {
      onTap = () => setState(() => _month = month);
    }
    var borderRadius = const BorderRadius.all(
      Radius.circular(_monthBorderRadius),
    );

    return Align(
      alignment: Alignment.center,
      child: AnimatedContainer(
        duration: animDurationDefault,
        height: _monthHeight,
        width: _monthWidth,
        decoration: BoxDecoration(
          color: isSelected ? context.colorApp : Colors.transparent,
          borderRadius: borderRadius,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            child: Padding(
              padding: insetsDefault,
              child: AnimatedDefaultTextStyle(
                duration: animDurationDefault,
                style: DefaultTextStyle.of(context).style.copyWith(
                  color: isSelected ? _colorAppBarContent : null,
                ),
                child: Text(
                  DateFormats.localized(
                    L10n.get.lib.dateFormatMonth,
                  ).format(DateTime(_year, month)),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
