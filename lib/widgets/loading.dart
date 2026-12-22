import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/res/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';

import '../res/dimen.dart';
import 'empty_or.dart';

class Loading extends StatelessWidget {
  static const _size = 20.0;
  static const _strokeWidth = 2.0;

  final EdgeInsets padding;
  final String? label;
  final bool isCentered;
  final bool isAppBar;
  final bool isShowing;
  final double size;

  const Loading({
    this.padding = insetsZero,
    this.label,
    this.isCentered = true,
    this.isAppBar = false,
    this.isShowing = true,
    this.size = _size,
  });

  /// A [Loading] widget to be used in an [AppBar].
  const Loading.appBar()
    : this(
        padding: const EdgeInsets.only(
          right: paddingDefault,
          top: paddingDefault,
        ),
        isCentered: true,
        isAppBar: true,
      );

  const Loading.minimized({bool isShowing = true, double size = _size})
    : this(
        isCentered: false,
        isAppBar: false,
        isShowing: isShowing,
        size: size,
      );

  @override
  Widget build(BuildContext context) {
    return EmptyOr(isShowing: isShowing, builder: _buildContent);
  }

  Widget _buildContent(BuildContext context) {
    final indicator = SizedBox.fromSize(
      size: Size(size, size),
      child: CircularProgressIndicator(
        strokeWidth: _strokeWidth,
        color: isAppBar
            ? AdairFlutterLibAppConfig.get.colorAppBarContent(
                context.isDarkTheme,
              )
            : null,
      ),
    );

    if (isCentered || isNotEmpty(label)) {
      return Padding(
        padding: padding,
        child: Column(
          mainAxisAlignment: isCentered
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            indicator,
            Container(height: paddingDefault),
            isEmpty(label) ? const SizedBox() : Text(label!),
          ],
        ),
      );
    } else {
      return Padding(padding: padding, child: indicator);
    }
  }
}
