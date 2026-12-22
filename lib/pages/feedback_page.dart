import 'dart:convert';

import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/managers/contact_info_manager.dart';
import 'package:adair_flutter_lib/managers/email_manager.dart';
import 'package:adair_flutter_lib/managers/properties_manager.dart';
import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/pages/scroll_page.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/utils/dialog.dart';
import 'package:adair_flutter_lib/utils/log.dart';
import 'package:adair_flutter_lib/utils/snack_bar.dart';
import 'package:adair_flutter_lib/utils/validator.dart';
import 'package:adair_flutter_lib/widgets/checkbox_input.dart';
import 'package:adair_flutter_lib/widgets/error_text.dart';
import 'package:adair_flutter_lib/widgets/input_controller.dart';
import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:adair_flutter_lib/widgets/restricted_width.dart';
import 'package:adair_flutter_lib/widgets/route_autofocus.dart';
import 'package:adair_flutter_lib/widgets/text_input.dart';
import 'package:adair_flutter_lib/wrappers/connection_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/device_info_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/io_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/package_info_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/purchases_wrapper.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';

/// Lets the user send a message to support, along with details about their app
/// and device.
///
/// Requires [PropertiesManager], [TimeManager], [ContactInfoManager], and
/// RevenueCat to be configured.
class FeedbackPage extends StatefulWidget {
  /// An optional page title.
  final String? title;

  /// An error to send with the message. When set, the user can't pick a
  /// feedback type, the message is optional, and the spam filter is skipped.
  final String? error;

  /// Shown to the user when [error] is set, such as to say what will be sent.
  final String? warningMessage;

  /// Extra information about [error] that's added to the email.
  final String? errorDetails;

  /// The app's database. When set, the user can choose to attach it.
  final String? databasePath;

  /// Another file the user can choose to attach, such as one that failed to
  /// import.
  final String? attachmentPath;

  /// The widest the page's content gets. Unrestricted when null.
  final double? maxWidth;

  /// Replaces the app bar's default back or close button.
  final Widget? leading;

  /// Wraps the page's button callbacks, such as to play a sound.
  final VoidCallback Function(VoidCallback)? wrapOnPressed;

  const FeedbackPage({
    super.key,
    this.title,
    this.error,
    this.warningMessage,
    this.errorDetails,
    this.databasePath,
    this.attachmentPath,
    this.maxWidth,
    this.leading,
    this.wrapOnPressed,
  });

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  static const _maxLengthMessage = 500;
  static const _userIdSuffixLength = 5;
  static const _unknown = "Unknown";
  static const _notApplicable = "N/A";

  final _log = const Log("FeedbackPage");
  final _messageNode = FocusNode();
  final _nameController = TextInputController();
  final _emailController = EmailInputController(required: true);
  late final TextInputController _messageController;

  var _type = _FeedbackType.bug;
  var _includesData = true;
  var _isSending = false;
  var _sendError = "";

  bool get _isError => isNotEmpty(widget.error);

  bool get _hasData =>
      isNotEmpty(widget.databasePath) || isNotEmpty(widget.attachmentPath);

  @override
  void initState() {
    super.initState();
    _messageController = TextInputController(
      // A message isn't required when an error is being sent.
      validator: _isError ? null : EmptyValidator(),
    );
    _nameController.value = ContactInfoManager.get.name;
    _emailController.value = ContactInfoManager.get.email;
  }

  @override
  void dispose() {
    _messageNode.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Padding(
      padding: insetsDefault,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: paddingSmall,
        children: [
          _buildWarning(),
          _buildName(),
          _buildEmail(),
          _buildType(),
          _buildData(),
          _buildMessage(),
          ErrorText(error: _sendError),
        ],
      ),
    );

    if (widget.maxWidth != null) {
      content = RestrictedWidth(maxWidth: widget.maxWidth!, child: content);
    }

    return ScrollPage(
      appBar: AppBar(
        leading: widget.leading,
        title: Text(widget.title ?? L10n.get.lib.feedbackPageTitle),
        actions: [_buildSend()],
      ),
      extendsBodyBehindAppBar: false,
      children: [content],
    );
  }

  Widget _buildSend() {
    if (_isSending) {
      return const Padding(
        padding: insetsHorizontalDefault,
        child: Center(child: Loading.minimized()),
      );
    }

    var isValid =
        _emailController.isValid(context) &&
        _messageController.isValid(context);
    return IconButton(
      onPressed: isValid ? _wrap(_send) : null,
      icon: const Icon(Icons.send),
    );
  }

  Widget _buildWarning() {
    if (!_isError || isEmpty(widget.warningMessage)) {
      return const SizedBox();
    }

    return Text(
      widget.warningMessage!,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: Colors.orange),
    );
  }

  Widget _buildName() {
    return RouteAutofocus(
      isEnabled: isEmpty(_nameController.value),
      child: TextInput.name(
        context,
        controller: _nameController,
        textInputAction: TextInputAction.next,
      ),
    );
  }

  Widget _buildEmail() {
    return RouteAutofocus(
      isEnabled:
          isNotEmpty(_nameController.value) && isEmpty(_emailController.value),
      child: TextInput.email(
        context,
        controller: _emailController,
        textInputAction: TextInputAction.next,
        validatesInitially: false,
        onSubmitted: () => FocusScope.of(context).requestFocus(_messageNode),
        // To update the send button.
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildType() {
    if (_isError) {
      return const SizedBox();
    }

    return RadioGroup<_FeedbackType>(
      groupValue: _type,
      onChanged: (type) => setState(() => _type = type ?? _type),
      child: Column(
        children: _FeedbackType.values
            .map(
              (type) => RadioListTile<_FeedbackType>(
                value: type,
                title: Text(_typeLabel(type)),
                contentPadding: insetsZero,
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildData() {
    if (!_hasData) {
      return const SizedBox();
    }

    return CheckboxInput(
      label: L10n.get.lib.feedbackPageSendData,
      description: L10n.get.lib.feedbackPageSendDataDescription,
      padding: insetsVerticalDefault,
      value: _includesData,
      onChanged: (value) => setState(() => _includesData = value),
    );
  }

  Widget _buildMessage() {
    return RouteAutofocus(
      isEnabled:
          isNotEmpty(_nameController.value) &&
          isNotEmpty(_emailController.value),
      child: TextInput(
        label: L10n.get.lib.feedbackPageMessage,
        controller: _messageController,
        capitalization: TextCapitalization.sentences,
        maxLength: _maxLengthMessage,
        focusNode: _messageNode,
        validatesInitially: false,
        // To update the send button.
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  VoidCallback _wrap(VoidCallback callback) =>
      widget.wrapOnPressed?.call(callback) ?? callback;

  String _typeLabel(_FeedbackType type) {
    switch (type) {
      case _FeedbackType.suggestion:
        return L10n.get.lib.feedbackPageSuggestionType;
      case _FeedbackType.feedback:
        return L10n.get.lib.feedbackPageFeedbackType;
      case _FeedbackType.bug:
        return L10n.get.lib.feedbackPageBugType;
    }
  }

  Future<void> _send() async {
    if (_isSending) {
      return;
    }

    setState(() {
      _isSending = true;
      _sendError = "";
    });

    if (!await ConnectionWrapper.get.hasInternetAccess()) {
      if (!mounted) {
        return;
      }
      setState(() => _isSending = false);
      showErrorSnackBar(context, L10n.get.lib.feedbackPageConnectionError);
      return;
    }

    var name = _nameController.value;
    var email = _emailController.value;
    var message = _messageController.value;
    var subject = _typeLabel(_type);

    var userId = _unknown;
    var userType = _unknown;
    try {
      var info = await PurchasesWrapper.get.getCustomerInfo();
      userId = info.originalAppUserId;
      userType = info.entitlements.active.isEmpty
          ? "Free"
          : info.entitlements.active.keys.join(", ");
    } catch (e) {
      _log.e(e, reason: "Fetching customer info for feedback");
    }

    var result = await EmailManager.get.send(
      appName: AdairFlutterLibAppConfig.get.appName(),
      replyToEmail: email ?? "",
      replyToName: name ?? "",
      subject: subject,
      text: await _emailText(userId: userId, userType: userType, type: subject),
      userMessage: message ?? "",
      attachments: await _attachments(userId),
      // Error reports don't require a message, and should never be dropped.
      isSpamFilterEnabled: !_isError,
    );

    if (result == EmailSendResult.failed) {
      _log.e(
        Exception("Error sending feedback"),
        reason: "Sending in-app feedback",
      );
    } else if (result == EmailSendResult.sent) {
      await ContactInfoManager.get.setName(name);
      await ContactInfoManager.get.setEmail(email);
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSending = false;
      _sendError = result == EmailSendResult.failed
          ? L10n.get.lib.feedbackPageErrorSending(
              PropertiesManager.get.supportEmail,
            )
          : "";
    });

    switch (result) {
      case EmailSendResult.failed:
        return;
      case EmailSendResult.rateLimited:
        showOkDialog(
          context: context,
          title: L10n.get.lib.emailRateLimitedTitle,
          description: Text(L10n.get.lib.emailRateLimitedMessage),
        );
      case EmailSendResult.sent:
        var navigator = Navigator.of(context);
        showOkDialog(
          context: context,
          title: L10n.get.lib.feedbackPageSentTitle,
          description: Text(L10n.get.lib.feedbackPageSentMessage),
          // Closes the dialog; DialogButton then closes this page.
          onTapOk: _wrap(navigator.pop),
        );
    }
  }

  Future<String> _emailText({
    required String userId,
    required String userType,
    required String type,
  }) async {
    var appVersion = (await PackageInfoWrapper.get.fromPlatform()).version;

    String? osVersion;
    String? deviceModel;
    String? deviceId;
    if (IoWrapper.get.isIOS) {
      var info = await DeviceInfoWrapper.get.iosInfo;
      osVersion = "${info.systemName} (${info.systemVersion})";
      deviceModel = info.utsname.machine;
      deviceId = info.identifierForVendor;
    } else if (IoWrapper.get.isAndroid) {
      var info = await DeviceInfoWrapper.get.androidInfo;
      osVersion = "Android (${info.version.sdkInt})";
      deviceModel = info.model;
      deviceId = info.id;
    }

    String valueOr(String? value, String fallback) =>
        isEmpty(value) ? fallback : value!;

    return [
      "App version: $appVersion",
      "OS version: ${valueOr(osVersion, _unknown)}",
      "Device: ${valueOr(deviceModel, _unknown)}",
      "Device ID: ${valueOr(deviceId, _unknown)}",
      "Device Locale: ${WidgetsBinding.instance.platformDispatcher.locale}",
      "RevenueCat ID: $userId",
      "User Type: $userType",
      "Feedback type: $type",
      "",
      "Error: ${valueOr(widget.error, _notApplicable)}",
      "Error Details: ${valueOr(widget.errorDetails, _notApplicable)}",
      "",
      "Name: ${valueOr(_nameController.value, _unknown)}",
      "Email: ${valueOr(_emailController.value, _unknown)}",
      "Message: ${valueOr(_messageController.value, _notApplicable)}",
    ].join("\n");
  }

  Future<List<EmailAttachment>> _attachments(String userId) async {
    if (!_hasData || !_includesData) {
      return [];
    }

    var appName = AdairFlutterLibAppConfig.get.appName().replaceAll(
      RegExp(r"\W"),
      "",
    );
    var idSuffix = userId.length > _userIdSuffixLength
        ? userId.substring(userId.length - _userIdSuffixLength)
        : userId;
    var date = DateFormat("yyyyMMddHHmm").format(TimeManager.get.now());

    var result = <EmailAttachment>[];
    if (isNotEmpty(widget.databasePath)) {
      await _addAttachment(
        result,
        path: widget.databasePath!,
        filename: "$appName-$idSuffix-$date.db",
        contentType: "application/x-sqlite3",
      );
    }
    if (isNotEmpty(widget.attachmentPath)) {
      await _addAttachment(
        result,
        path: widget.attachmentPath!,
        filename: widget.attachmentPath!.split("/").last,
        contentType: "application/octet-stream",
      );
    }
    return result;
  }

  /// A file that can't be read is left out, so the message is still sent.
  Future<void> _addAttachment(
    List<EmailAttachment> attachments, {
    required String path,
    required String filename,
    required String contentType,
  }) async {
    try {
      attachments.add(
        EmailAttachment(
          filename: filename,
          contentType: contentType,
          base64Content: base64Encode(
            await IoWrapper.get.file(path).readAsBytes(),
          ),
        ),
      );
    } catch (e) {
      _log.e(e, reason: "Reading feedback attachment");
    }
  }
}

enum _FeedbackType { suggestion, feedback, bug }
