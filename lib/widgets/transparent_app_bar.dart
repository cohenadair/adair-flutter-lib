import 'package:adair_flutter_lib/res/theme.dart';
import 'package:material_ui/material_ui.dart';

import '../adair_flutter_lib_app_config.dart';

class TransparentAppBar extends AppBar {
  static const double _elevation = 0.0;

  TransparentAppBar(
    BuildContext context, {
    Widget? leading,
    VoidCallback? onCloseOverride,
  }) : super(
         backgroundColor: Colors.transparent,
         elevation: _elevation,
         leading:
             leading ??
             CloseButton(
               color: AdairFlutterLibAppConfig.get.colorAppTheme,
               onPressed: onCloseOverride,
             ),
         systemOverlayStyle: context.appBarSystemStyle,
       );
}
