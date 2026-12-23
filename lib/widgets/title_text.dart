import 'package:material_ui/material_ui.dart';

import '../res/dimen.dart';
import '../res/theme.dart';

class TitleText extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  final TextStyle Function(BuildContext) _style;
  final double _offset;

  const TitleText.style1(this.text, {this.align, this.overflow, this.maxLines})
    : _style = _style1,
      _offset = 2.0;

  const TitleText.style2(this.text, {this.align, this.overflow, this.maxLines})
    : _style = _style2,
      _offset = 1.0;

  static TextStyle _style1(BuildContext context) => context.styleTitle1;

  static TextStyle _style2(BuildContext context) => context.styleTitle2;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // For large text, there is some additional leading padding for some
      // reason, so large text won't horizontally align with widgets around it.
      // Offset the leading padding to compensate for this.
      padding: EdgeInsets.only(
        left: paddingDefault - _offset,
        right: paddingDefault,
      ),
      child: Text(
        text,
        style: _style(context),
        textAlign: align,
        overflow: overflow,
        maxLines: maxLines,
      ),
    );
  }
}
