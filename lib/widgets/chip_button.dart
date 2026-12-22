import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';

import '../adair_flutter_lib_app_config.dart';
import '../res/style.dart';

/// An [ActionChip] wrapper.
class ChipButton extends StatelessWidget {
  static const double _iconSize = 20.0;
  static const double _fontSize = 13.0;

  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final VoidCallback? onPressed;

  ChipButton({
    required this.label,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.onPressed,
  }) : assert(isNotEmpty(label));

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: icon == null
          ? null
          : Icon(icon, size: _iconSize, color: textColor ?? Colors.black),
      label: Text(
        label,
        style: TextStyle(
          color: textColor ?? Colors.black,
          fontSize: _fontSize,
          fontWeight: fontWeightBold,
        ),
      ),
      backgroundColor:
          backgroundColor ?? AdairFlutterLibAppConfig.get.colorAppTheme,
      disabledColor:
          backgroundColor ?? AdairFlutterLibAppConfig.get.colorAppTheme,
      pressElevation: 1,
      onPressed: onPressed,
    );
  }
}
