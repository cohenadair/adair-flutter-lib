import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/pages/scroll_page.dart';
import 'package:adair_flutter_lib/res/theme.dart';
import 'package:adair_flutter_lib/widgets/app_color_icon.dart';
import 'package:adair_flutter_lib/widgets/empty_or.dart';
import 'package:adair_flutter_lib/widgets/tinted_svg_picture.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';

import '../l10n/l10n.dart';
import '../managers/subscription_manager.dart';
import '../res/anim.dart';
import '../res/dimen.dart';
import '../res/style.dart';
import '../utils/dialog.dart';
import '../utils/log.dart';
import '../widgets/loading.dart';
import '../widgets/question_answer_link.dart';
import '../widgets/title_text.dart';
import '../widgets/work_result.dart';
import '../wrappers/io_wrapper.dart';

class ProPage extends StatefulWidget {
  final List<ProPageFeatureRow> features;
  final Widget? footnote;
  final bool embedsInScrollPage;
  final EdgeInsets logoPadding;

  const ProPage({
    this.features = const [],
    this.footnote,
    this.embedsInScrollPage = true,
    this.logoPadding = insetsVerticalDefault,
  });

  @override
  ProPageState createState() => ProPageState();
}

class ProPageState extends State<ProPage> {
  static const _logoHeight = 150.0;
  static const _maxButtonsContainerWidth = 350.0;

  final _log = Log("ProPage");
  late Future<Subscriptions?> _subscriptionsFuture;
  var _isPendingTransaction = false;

  @override
  void initState() {
    super.initState();
    _subscriptionsFuture = SubscriptionManager.get.subscriptions();
  }

  @override
  Widget build(BuildContext context) {
    var children = [
      Container(height: paddingDefault),
      _buildLogo(),
      Text(
        L10n.get.lib.proPageUpgradeTitle(AdairFlutterLibAppConfig.get.appName),
        style: context.styleTitle2,
        textAlign: TextAlign.center,
      ),
      Container(height: paddingSmall),
      TitleText.style1(L10n.get.lib.proPageProTitle),
      Container(height: paddingSmall),
      const AppColorIcon(Icons.stars),
      Container(height: paddingXL),
      Column(spacing: paddingDefault, children: widget.features),
      Container(height: paddingXL),
      _buildSubscriptionState(),
      _buildFootnote(),
    ];

    if (widget.embedsInScrollPage) {
      // There's no app bar to set the status bar style, so without this the
      // previous page's style, such as light text, would carry over.
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: context.statusBarStyle,
        child: ScrollPage(
          children: [
            Stack(
              children: [
                Padding(
                  padding: insetsTiny,
                  child: CloseButton(
                    onPressed: () => Navigator.of(context).pop(),
                    color: AdairFlutterLibAppConfig.get.colorAppTheme,
                  ),
                ),
                Padding(
                  padding: insetsHorizontalDefaultBottomDefault,
                  child: Column(children: children),
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      return Column(children: children);
    }
  }

  Widget _buildLogo() {
    return Padding(
      padding: widget.logoPadding,
      child: TintedSvgPicture(
        AdairFlutterLibAppConfig.get.proLogo,
        maxHeight: _logoHeight,
      ),
    );
  }

  Widget _buildSubscriptionState() {
    Widget child;

    if (_isPendingTransaction) {
      child = const Loading();
    } else if (SubscriptionManager.get.isPro) {
      child = WorkResult.success(
        description: L10n.get.lib.proPageUpgradeSuccess,
      );
    } else {
      child = FutureBuilder<Subscriptions?>(
        future: _subscriptionsFuture,
        builder: (context, snapshot) {
          return AnimatedSwitcher(
            duration: animDurationDefault,
            child: snapshot.connectionState != ConnectionState.done
                ? const Loading()
                : _buildSubscriptionOptions(snapshot.data),
          );
        },
      );
    }

    return AnimatedSwitcher(duration: animDurationDefault, child: child);
  }

  Widget _buildSubscriptionOptions(Subscriptions? subscriptions) {
    if (subscriptions == null) {
      return WorkResult.error(description: L10n.get.lib.proPageFetchError);
    }

    return Column(
      children: [
        Container(
          constraints: const BoxConstraints(
            maxWidth: _maxButtonsContainerWidth,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSubscriptionButton(
                sub: subscriptions.yearly,
                priceCallback: L10n.get.lib.proPageYearlyTitle,
                trialCallback: L10n.get.lib.proPageYearlyTrial,
                billingFrequencyText: L10n.get.lib.proPageYearlySubtext,
              ),
              Container(width: paddingDefault),
              _buildSubscriptionButton(
                sub: subscriptions.monthly,
                priceCallback: L10n.get.lib.proPageMonthlyTitle,
                trialCallback: L10n.get.lib.proPageMonthlyTrial,
                billingFrequencyText: L10n.get.lib.proPageMonthlySubtext,
              ),
            ],
          ),
        ),
        Container(height: paddingDefault),
        QuestionAnswerLink(
          textAlign: TextAlign.center,
          question: L10n.get.lib.proPageRestoreQuestion,
          actionText: L10n.get.lib.proPageRestoreAction,
          action: _restoreSubscription,
        ),
        Container(height: paddingDefault),
        Text(
          IoWrapper.get.isAndroid
              ? L10n.get.lib.proPageDisclosureAndroid
              : L10n.get.lib.proPageDisclosureApple,
          style: context.styleSubtext,
        ),
      ],
    );
  }

  Widget _buildSubscriptionButton({
    required Subscription sub,
    required String Function(String) priceCallback,
    required String Function(int) trialCallback,
    required String billingFrequencyText,
  }) {
    assert(isNotEmpty(billingFrequencyText));

    Widget trialLengthWidget = const SizedBox();
    var trialLength = sub.trialLengthDays;
    if (trialLength != null) {
      trialLengthWidget = Padding(
        padding: insetsBottomTiny,
        child: Text(trialCallback(trialLength)),
      );
    }

    return Expanded(
      child: ElevatedButton(
        child: Padding(
          padding: insetsVerticalSmall,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                priceCallback(sub.price),
                // Only the size is set, so the button's text color is used.
                style: TextStyle(
                  fontSize: context.stylePrimary.fontSize,
                  fontWeight: fontWeightBold,
                ),
              ),
              Container(height: paddingTiny),
              trialLengthWidget,
              Text(
                billingFrequencyText,
                style: TextStyle(fontSize: context.styleSubtext.fontSize),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        onPressed: () => _purchaseSubscription(sub),
      ),
    );
  }

  Widget _buildFootnote() {
    if (widget.footnote == null) {
      return const SizedBox();
    }
    return Padding(padding: insetsTopDefault, child: widget.footnote);
  }

  Future<void> _restoreSubscription() async {
    _setIsPendingTransaction(true);
    var result = await SubscriptionManager.get.restoreSubscription();

    if (!mounted) {
      return;
    }

    _setIsPendingTransaction(false);

    String? dialogMessage;
    switch (result) {
      case RestoreSubscriptionResult.noSubscriptionsFound:
        dialogMessage = IoWrapper.get.isAndroid
            ? L10n.get.lib.proPageRestoreNoneFoundGooglePlay
            : L10n.get.lib.proPageRestoreNoneFoundAppStore;
        break;
      case RestoreSubscriptionResult.error:
        dialogMessage = L10n.get.lib.proPageRestoreError;
        break;
      case RestoreSubscriptionResult.success:
        // Nothing to do.
        break;
    }

    if (isNotEmpty(dialogMessage)) {
      showErrorDialog(context: context, description: Text(dialogMessage!));
    }
  }

  Future<void> _purchaseSubscription(Subscription sub) async {
    _setIsPendingTransaction(true);

    try {
      await SubscriptionManager.get.purchaseSubscription(sub);
    } catch (e, stackTrace) {
      _log.e(e, stackTrace: stackTrace, reason: "Purchasing subscription");
    }

    if (!mounted) {
      return;
    }

    _setIsPendingTransaction(false);
  }

  void _setIsPendingTransaction(bool pending) {
    setState(() => _isPendingTransaction = pending);
  }
}

class ProPageFeatureRow extends StatelessWidget {
  final String description;
  final String? subtext;

  const ProPageFeatureRow(this.description, {this.subtext});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                description,
                style: context.stylePrimary,
                overflow: TextOverflow.visible,
              ),
              EmptyOr(
                isShowing: isNotEmpty(subtext),
                builder: (_) => Text(
                  subtext!,
                  style: context.styleSecondary,
                  overflow: TextOverflow.visible,
                ),
              ),
            ],
          ),
        ),
        Container(width: paddingDefault),
        const Icon(
          Icons.check_circle_outline,
          color: Colors.green,
          size: iconSizeLarge,
        ),
      ],
    );
  }
}
