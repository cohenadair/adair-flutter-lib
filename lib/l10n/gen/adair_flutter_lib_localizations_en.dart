// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'adair_flutter_lib_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdairFlutterLibLocalizationsEn extends AdairFlutterLibLocalizations {
  AdairFlutterLibLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get add => 'Add';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get ok => 'Ok';

  @override
  String get error => 'Error';

  @override
  String get warning => 'Warning';

  @override
  String get continueString => 'Continue';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String yearsFormat(int numOfYears) {
    return '${numOfYears}y';
  }

  @override
  String daysFormat(int numOfDays) {
    return '${numOfDays}d';
  }

  @override
  String hoursFormat(int numOfHours) {
    return '${numOfHours}h';
  }

  @override
  String minutesFormat(int numOfMinutes) {
    return '${numOfMinutes}m';
  }

  @override
  String secondsFormat(int numOfSeconds) {
    return '${numOfSeconds}s';
  }

  @override
  String dateTimeFormat(String date, String time) {
    return '$date at $time';
  }

  @override
  String dateRangeFormat(String from, String to) {
    return '$from to $to';
  }

  @override
  String monthDayOrdinalFormat(String month, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': '$month 1st',
      '2': '$month 2nd',
      '3': '$month 3rd',
      '21': '$month 21st',
      '22': '$month 22nd',
      '23': '$month 23rd',
      '31': '$month 31st',
      'other': '$month ${day}th',
    });
    return '$_temp0';
  }

  @override
  String dateWithYearFormat(String date, String year) {
    return '$date, $year';
  }

  @override
  String dateTimeRangeSameDayFormat(
    String date,
    String startTime,
    String endTime,
  ) {
    return '$date from $startTime to $endTime';
  }

  @override
  String get now => 'Now';

  @override
  String get durationAllDates => 'All dates';

  @override
  String get durationToday => 'Today';

  @override
  String get durationYesterday => 'Yesterday';

  @override
  String get durationThisWeek => 'This week';

  @override
  String get durationThisMonth => 'This month';

  @override
  String get durationThisYear => 'This year';

  @override
  String get durationLastWeek => 'Last week';

  @override
  String get durationLastMonth => 'Last month';

  @override
  String get durationLastYear => 'Last year';

  @override
  String get durationLast7Days => 'Last 7 days';

  @override
  String get durationLast14Days => 'Last 14 days';

  @override
  String get durationLast30Days => 'Last 30 days';

  @override
  String get durationLast60Days => 'Last 60 days';

  @override
  String get durationLast12Months => 'Last 12 months';

  @override
  String get durationCustom => 'Custom';

  @override
  String proPageUpgradeTitle(String appName) {
    return 'Upgrade to $appName';
  }

  @override
  String get proPageProTitle => 'Pro';

  @override
  String proPageYearlyTitle(String price) {
    return '$price/year';
  }

  @override
  String proPageYearlyTrial(int numOfDays) {
    return '+$numOfDays days free';
  }

  @override
  String get proPageYearlySubtext => 'Billed annually';

  @override
  String proPageMonthlyTitle(String price) {
    return '$price/month';
  }

  @override
  String proPageMonthlyTrial(int numOfDays) {
    return '+$numOfDays days free';
  }

  @override
  String get proPageMonthlySubtext => 'Billed monthly';

  @override
  String get proPageFetchError =>
      'Unable to fetch subscription options. Please ensure your device is connected to the internet and try again.';

  @override
  String get proPageUpgradeSuccess => 'Congratulations, you are a Pro user!';

  @override
  String get proPageRestoreQuestion => 'Subscribed to Pro on another device?';

  @override
  String get proPageRestoreAction => 'Restore.';

  @override
  String get proPageRestoreNoneFoundAppStore =>
      'There were no previous purchases found. Please ensure you are signed in to the same Apple ID with which you made the original purchase.';

  @override
  String get proPageRestoreNoneFoundGooglePlay =>
      'There were no previous purchases found. Please ensure you are signed in to the same Google account with which you made the original purchase.';

  @override
  String get proPageRestoreError =>
      'Unexpected error occurred. Please ensure your device is connected to the internet and try again.';

  @override
  String get proPageDisclosureApple =>
      'Cancel anytime. Billing starts after the free trial period ends. The free trial period is only valid for new subscribers. Subscriptions automatically renew unless cancelled at least 24 hours before the end of the current subscription period. All subscriptions can be managed through the App Store. Any unused portion of the free trial will be forfeited when a subscription is purchased.';

  @override
  String get proPageDisclosureAndroid =>
      'Cancel anytime. Billing starts after the free trial period ends. The free trial period is only valid for new subscribers. Subscriptions automatically renew unless cancelled at least 24 hours before the end of the current subscription period. All subscriptions can be managed through the Google Play Store. Any unused portion of the free trial will be forfeited when a subscription is purchased.';

  @override
  String get dateFormatMonth => 'MMM';

  @override
  String get dateFormatMonthDay => 'MMM d';

  @override
  String get dateFormatMonthDayYear => 'MMM d, yyyy';

  @override
  String get dateFormatMonthDayYearFull => 'MMMM d, yyyy';

  @override
  String get dateFormatMonthFull => 'MMMM';

  @override
  String get dateFormatMonthYearFull => 'MMMM yyyy';

  @override
  String get dateFormatWeekDay => 'E';

  @override
  String get dateFormatWeekDayFull => 'EEEE';

  @override
  String get no => 'No';

  @override
  String get yes => 'Yes';

  @override
  String get proChipButtonLabel => 'Pro';

  @override
  String get notificationPermissionPageTitle => 'Notify';

  @override
  String get setPermissionButton => 'Set Permission';

  @override
  String get signInPageEmailLabel => 'Email';

  @override
  String get signInPagePasswordLabel => 'Password';

  @override
  String get signInPageSignInButton => 'Sign In';

  @override
  String landingPageInitError(Object appName) {
    return 'Uh oh! Something went wrong during initialization. The $appName team has been notified, and we apologize for the inconvenience.';
  }

  @override
  String get by => 'by';

  @override
  String get signInPageErrorInvalidEmail => 'Invalid email address format.';

  @override
  String get signInPageErrorNetworkFailed =>
      'Please check your network connection and try again.';

  @override
  String get signInPageErrorOperationNotAllowed =>
      'Email and password sign in is disabled for this app.';

  @override
  String get signInPageErrorTokenExpired =>
      'Authentication has expired. Please try again.';

  @override
  String get signInPageErrorTooManyRequests =>
      'Sign in has been throttled. Please try again later.';

  @override
  String get signInPageErrorUserDisabled => 'User has been disabled.';

  @override
  String get signInPageErrorUserNotFound =>
      'No user exists with the given email address.';

  @override
  String get signInPageErrorInvalidCredentials =>
      'Incorrect email and password combination.';

  @override
  String get signInPageErrorGeneric =>
      'An error occurred while signing in. Please try again.';

  @override
  String get inputNameLabel => 'Name';

  @override
  String get inputDescriptionLabel => 'Description';

  @override
  String get inputEmailLabel => 'Email';

  @override
  String get inputGenericRequired => 'Required';

  @override
  String get inputInvalidNumber => 'Invalid number input';

  @override
  String get inputInvalidEmail => 'Invalid email format';

  @override
  String inputUnknownError(Object code) {
    return 'Unknown error ($code).';
  }

  @override
  String inputErrorWithDetails(Object details) {
    return '$details';
  }

  @override
  String get emailRateLimitedTitle => 'Please Wait';

  @override
  String get emailRateLimitedMessage =>
      'You\'ve recently sent us a message. Please wait a few minutes before sending another.';

  @override
  String get signInPageResetPasswordButton => 'Reset Password';

  @override
  String get signInPageResetPasswordDialogTitle => 'Reset Password';

  @override
  String get signInPageResetPasswordDialogMessage =>
      'Enter your email address and we\'ll send you instructions to reset your password.';

  @override
  String get signInPageResetPasswordDialogAction => 'Reset';

  @override
  String get signInPageResetPasswordConfirmation =>
      'If an account exists for that email address, you\'ll receive a password reset link shortly. Be sure to check your spam or junk folder if it doesn\'t arrive.';

  @override
  String get signInPageResetPasswordUnavailableError =>
      'We couldn\'t send the reset email. Please try again later.';

  @override
  String get version => 'Version';

  @override
  String get feedbackPageTitle => 'Send Feedback';

  @override
  String get feedbackPageMessage => 'Message';

  @override
  String get feedbackPageBugType => 'Bug';

  @override
  String get feedbackPageSuggestionType => 'Suggestion';

  @override
  String get feedbackPageFeedbackType => 'Feedback';

  @override
  String get feedbackPageSendData => 'Send Data';

  @override
  String get feedbackPageSendDataDescription =>
      'Your app data, excluding photos, will be sent to help our investigation.';

  @override
  String get feedbackPageSentTitle => 'Sent';

  @override
  String get feedbackPageSentMessage =>
      'Message successfully sent. Please allow 1-2 business days for a reply.';

  @override
  String get feedbackPageConnectionError =>
      'No internet connection. Please check your connection and try again.';

  @override
  String feedbackPageErrorSending(String email) {
    return 'Error sending feedback. Please try again later, or email $email directly.';
  }

  @override
  String rateApp(String appName) {
    return 'Rate $appName';
  }

  @override
  String get rateAppError =>
      'Unable to open the app store. Please make sure it is installed and enabled.';
}

/// The translations for English, as used in the United States (`en_US`).
class AdairFlutterLibLocalizationsEnUs extends AdairFlutterLibLocalizationsEn {
  AdairFlutterLibLocalizationsEnUs() : super('en_US');

  @override
  String get proPageDisclosureApple =>
      'Cancel anytime. Billing starts after the free trial period ends. The free trial period is only valid for new subscribers. Subscriptions automatically renew unless canceled at least 24 hours before the end of the current subscription period. All subscriptions can be managed through the App Store. Any unused portion of the free trial will be forfeited when a subscription is purchased.';

  @override
  String get proPageDisclosureAndroid =>
      'Cancel anytime. Billing starts after the free trial period ends. The free trial period is only valid for new subscribers. Subscriptions automatically renew unless canceled at least 24 hours before the end of the current subscription period. All subscriptions can be managed through the Google Play Store. Any unused portion of the free trial will be forfeited when a subscription is purchased.';
}
