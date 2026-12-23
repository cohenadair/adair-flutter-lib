import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/utils/log.dart';
import 'package:adair_flutter_lib/utils/snack_bar.dart';
import 'package:adair_flutter_lib/wrappers/in_app_review_wrapper.dart';
import 'package:flutter/widgets.dart';

const _log = Log("StoreUtils");

/// Opens the app's App Store review page, or its Google Play listing, so the
/// user can rate it. Meant for a "Rate" button; to ask for a rating without
/// the user leaving the app, use `AppReviewManager`.
Future<void> openStoreListing(BuildContext context) async {
  try {
    await InAppReviewWrapper.get.openStoreListing(
      appStoreId: AdairFlutterLibAppConfig.get.appStoreId,
    );
  } catch (e) {
    _log.e(e, reason: "Opening store listing");
    if (context.mounted) {
      showErrorSnackBar(context, L10n.get.lib.rateAppError);
    }
  }
}
