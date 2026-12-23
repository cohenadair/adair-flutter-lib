import 'package:adair_flutter_lib/res/theme.dart';
import 'package:material_ui/material_ui.dart';

class RightChevronIcon extends StatelessWidget {
  // Not const, so the color is updated when the app's theme mode changes.
  // ignore: prefer_const_constructors_in_immutables
  RightChevronIcon();

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.chevron_right, color: context.colorGreyAccent);
  }
}
