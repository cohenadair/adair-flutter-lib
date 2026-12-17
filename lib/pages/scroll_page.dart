import 'package:adair_flutter_lib/widgets/nav_rail_content.dart';
import 'package:adair_flutter_lib/widgets/restricted_width.dart';
import 'package:material_ui/material_ui.dart';

import '../res/dimen.dart';

class ScrollPage extends StatelessWidget {
  final ScrollController? controller;
  final AppBar? appBar;
  final List<Widget> children;

  /// See [Scaffold.persistentFooterButtons].
  final List<Widget> footer;

  final EdgeInsets padding;
  final double spacing;
  final CrossAxisAlignment crossAxisAlignment;

  /// See [Scaffold.extendBodyBehindAppBar].
  final bool extendsBodyBehindAppBar;

  final bool enablesHorizontalSafeArea;
  final bool centersContent;
  final bool restrictsWidth;
  final bool isNavRailContent;

  /// When non-null, material swipe-to-refresh feature is enabled. See
  /// [RefreshIndicator.onRefresh].
  final Future<void> Function()? onRefresh;

  /// Sets the [RefreshIndicator] key, which can be used to hide/show the
  /// refresh indicator programmatically. This field is ignored if [onRefresh]
  /// is null.
  final Key? refreshIndicatorKey;

  /// See [Scaffold.floatingActionButton].
  final Widget? floatingActionButton;

  /// See [Scaffold.persistentFooterDecoration].
  final BoxDecoration? persistentFooterDecoration;

  const ScrollPage({
    this.controller,
    this.appBar,
    this.children = const [],
    this.footer = const [],
    this.padding = insetsZero,
    this.spacing = 0.0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.extendsBodyBehindAppBar = true,
    this.enablesHorizontalSafeArea = true,
    this.centersContent = false,
    this.restrictsWidth = false,
    this.isNavRailContent = false,
    this.onRefresh,
    this.refreshIndicatorKey,
    this.floatingActionButton,
    this.persistentFooterDecoration,
  }) : assert(
         isNavRailContent && !extendsBodyBehindAppBar || !isNavRailContent,
         "Rounded corner will not show if rail content extends beneath the app bar.",
       );

  @override
  Widget build(BuildContext context) {
    // TODO: Scrollable area should take up entire screen/parent, or drag
    //  effect (when not scrollable) on Android should be disabled if content
    //  doesn't actually require scrolling.
    // TODO: When centersContent is true, the content needs to be centered
    //  within the scroll view, rather than the scroll view itself being
    //  centered within the parent (for the same reason as above). Should test
    //  what happens on a native Android app and mimic that behaviour.

    Widget scrollView = SingleChildScrollView(
      // Apply vertical padding inside the child Column so scrolling isn't
      // cut off.
      padding: padding.copyWith(top: 0, bottom: 0),
      // Ensures view is scrollable, even when items don't exceed screen size.
      // This only applies when a persistent footer isn't being used.
      physics: footer.isEmpty ? const AlwaysScrollableScrollPhysics() : null,
      // Must clip. With Clip.none, the page's background disappears while
      // its route animates out if the page is scrolled away from the top.
      // iOS over-scroll stays inside the viewport, so clipping doesn't cut
      // off items (checked on an iPhone with a page that extends behind its
      // app bar, the default).
      clipBehavior: Clip.hardEdge,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      controller: controller,
      child: SafeArea(
        left: enablesHorizontalSafeArea,
        right: enablesHorizontalSafeArea,
        child: Column(
          crossAxisAlignment: crossAxisAlignment,
          spacing: spacing,
          children: [
            Container(height: padding.top),
            ...children,
            Container(height: padding.bottom),
          ],
        ),
      ),
    );

    if (centersContent) {
      scrollView = Center(child: scrollView);
    }

    var child = scrollView;
    if (onRefresh != null) {
      child = RefreshIndicator(
        key: refreshIndicatorKey,
        onRefresh: onRefresh!,
        child: scrollView,
      );
    }

    if (restrictsWidth) {
      child = RestrictedWidth(child: child);
    }

    if (isNavRailContent) {
      child = NavRailContent(child: child);
    }

    return Scaffold(
      appBar: appBar,
      extendBodyBehindAppBar: extendsBodyBehindAppBar,
      persistentFooterButtons: footer.isEmpty ? null : footer,
      persistentFooterDecoration: persistentFooterDecoration,
      floatingActionButton: floatingActionButton,
      body: child,
    );
  }
}
