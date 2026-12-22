import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/l10n/l10n.dart';
import 'package:adair_flutter_lib/managers/auth_manager.dart';
import 'package:adair_flutter_lib/pages/scroll_page.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/utils/dialog.dart';
import 'package:adair_flutter_lib/utils/widget.dart';
import 'package:adair_flutter_lib/widgets/app_version.dart';
import 'package:adair_flutter_lib/widgets/button.dart';
import 'package:adair_flutter_lib/widgets/error_text.dart';
import 'package:adair_flutter_lib/widgets/input_controller.dart';
import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:adair_flutter_lib/widgets/plain_splash_screen.dart';
import 'package:adair_flutter_lib/widgets/text_input.dart';
import 'package:adair_flutter_lib/widgets/tinted_svg_picture.dart';
import 'package:adair_flutter_lib/wrappers/firebase_auth_wrapper.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/log.dart';
import 'landing_page.dart';

// TODO: Support other providers (Apple, Google at a minimum).
class SignInPage extends StatefulWidget {
  final SignInPageInfo info;
  final WidgetCallback homeBuilder;

  const SignInPage({required this.info, required this.homeBuilder});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  static const _logoMaxWidth = 300.0;
  static const _logoMaxHeight = 200.0;

  late final Stream<User?> _authStateStream;

  final _emailController = EmailInputController(required: false);
  final _passwordController = TextInputController();
  final _log = Log("SignInPage");

  var _error = "";
  var _isInitialized = false;
  var _isInitializing = false;
  var _isSigningIn = false;

  @override
  void initState() {
    super.initState();
    _authStateStream = FirebaseAuthWrapper.get.authStateChanges();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStateStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          _log.e(snapshot.error!, reason: "Fetching auth state");
          return LandingPage(hasError: true);
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return PlainSplashScreen();
        }

        // Not signed in.
        if (!snapshot.hasData) {
          if (_isInitialized || _isInitializing) {
            // Reset so subsequent logins trigger post-sign in verification.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) {
                return;
              }
              setState(() {
                _isInitialized = false;
                _isInitializing = false;
              });
            });
          }
          return _buildPage(context);
        }

        if (_isSigningIn) {
          return _buildPage(context);
        }

        if (!_isInitialized) {
          if (!_isInitializing) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _initForCurrentUser(),
            );
          }
          return PlainSplashScreen();
        }

        return widget.homeBuilder(context);
      },
    );
  }

  Widget _buildPage(BuildContext context) {
    return ScrollPage(
      restrictsWidth: true,
      padding: insetsDefault,
      spacing: paddingDefault,
      centersContent: true,
      footer: [const Center(child: AppVersion())],
      persistentFooterDecoration: const BoxDecoration(),
      children: [
        _buildLogo(),
        _buildEmailField(context),
        _buildPasswordField(context),
        _buildResetPassword(context),
        _buildError(context),
        _buildSignInButton(context),
      ],
    );
  }

  Widget _buildLogo() {
    return Padding(
      padding: insetsDefault,
      child:
          widget.info.logo ??
          TintedSvgPicture(
            AdairFlutterLibAppConfig.get.signInLogo,
            maxWidth: _logoMaxWidth,
            maxHeight: _logoMaxHeight,
          ),
    );
  }

  Widget _buildEmailField(BuildContext context) {
    return TextInput.email(
      context,
      controller: _emailController,
      textInputAction: TextInputAction.next,
      hideMaxLength: true, // Not needed for login.
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildPasswordField(BuildContext context) {
    // TODO: Refactor to TextInput.password constructor.
    return TextInput(
      label: L10n.get.lib.signInPagePasswordLabel,
      controller: _passwordController,
      obscuresText: true,
      maxLines: 1,
      maxLength: null,
      textInputAction: TextInputAction.done,
      onChanged: (_) => setState(() {}),
      onSubmitted: _isInputValid() ? _signIn : null,
    );
  }

  Widget _buildResetPassword(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => _ResetPasswordDialog(
            initialEmail: _emailController.editingController.text,
            sendPasswordResetEmail: widget.info.sendPasswordResetEmail,
          ),
        ),
        child: Text(L10n.get.lib.signInPageResetPasswordButton),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    return ErrorText(error: _error);
  }

  Widget _buildSignInButton(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Spacer(),
        _isSigningIn ? Loading.minimized() : const SizedBox(),
        const SizedBox(width: paddingDefault),
        Button(
          text: L10n.get.lib.signInPageSignInButton,
          onPressed: _isInputValid() && !_isSigningIn ? _signIn : null,
        ),
      ],
    );
  }

  bool _isInputValid() =>
      _emailController.editingController.text.isNotEmpty &&
      _passwordController.editingController.text.isNotEmpty;

  /// Runs [SignInPageInfo.postSignInVerification] and returns the error to
  /// show the user, or an empty string on success.
  Future<String> _runPostSignInVerification() async {
    try {
      return await widget.info.postSignInVerification?.call() ?? "";
    } on FirebaseAuthException catch (e) {
      if (e.code == "internal-error") {
        // A generic SDK-level catch-all that clears itself on retry and
        // carries no diagnostic value beyond what the code already says, so
        // there's nothing useful to log.
        return L10n.get.lib.signInPageErrorGeneric;
      }
      if (e.code == "network-request-failed") {
        // The device is offline or the connection dropped. Expected, and
        // not something the app can fix, so it isn't logged.
        return L10n.get.lib.signInPageErrorNetworkFailed;
      }
      _log.e(e, reason: "Post-sign in verification");
      return L10n.get.lib.signInPageErrorGeneric;
    } catch (e, stackTrace) {
      _log.e(e, stackTrace: stackTrace, reason: "Post-sign in verification");
      return L10n.get.lib.signInPageErrorGeneric;
    }
  }

  Future<void> _initForCurrentUser() async {
    if (_isInitializing || _isInitialized) {
      return;
    }

    // The auth state stream can deliver a stale "signed in" snapshot after
    // the user has already been signed out (e.g. by a failed
    // postSignInVerification in _signIn). There's nothing to verify in that
    // case, so bail out rather than re-running verification against a user
    // who is no longer signed in.
    if (FirebaseAuthWrapper.get.currentUser == null) {
      return;
    }

    setState(() {
      _isInitializing = true;
      _error = "";
    });

    final error = await _runPostSignInVerification();

    if (error.isNotEmpty) {
      await AuthManager.get.signOut();
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isInitializing = false;
      _isInitialized = error.isEmpty;
      _error = error;
    });
  }

  // TODO: #26 - Move the sign-in flow (sign in, run postSignInVerification, and
  // sign out on failure) to AuthManager, leaving only UI state here.
  Future<void> _signIn() async {
    setState(() {
      _isSigningIn = true;
      _error = "";
    });

    var error = "";
    try {
      await FirebaseAuthWrapper.get.signInWithEmailAndPassword(
        email: _emailController.editingController.text,
        password: _passwordController.editingController.text,
      );
    } on FirebaseAuthException catch (e) {
      error = _errorMessage(e.code);
    }

    if (error.isEmpty) {
      error = await _runPostSignInVerification();
    }

    // Something bad happened. Make sure we're signed out.
    if (error.isNotEmpty) {
      await AuthManager.get.signOut();
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSigningIn = false;
      _isInitialized = error.isEmpty;
      _error = error;

      // Clear password field on successful sign in so it must be re-entered
      // when the user signs out.
      if (_error.isEmpty) {
        _passwordController.clearText();
      }
    });
  }

  // TODO: Should probably only handle common errors here, and the generic
  //  "unknown" text is enough for uncommon ones.
  String _errorMessage(String code) {
    // Possible codes: https://pub.dev/documentation/firebase_auth/latest/firebase_auth/FirebaseAuth/signInWithEmailAndPassword.html
    switch (code) {
      case "invalid-email":
        return L10n.get.lib.signInPageErrorInvalidEmail;
      case "user-disabled":
        return L10n.get.lib.signInPageErrorUserDisabled;
      case "user-not-found":
        return L10n.get.lib.signInPageErrorUserNotFound;
      case "too-many-requests":
        return L10n.get.lib.signInPageErrorTooManyRequests;
      case "user-token-expired":
        return L10n.get.lib.signInPageErrorTokenExpired;
      case "network-request-failed":
        return L10n.get.lib.signInPageErrorNetworkFailed;
      case "INVALID_LOGIN_CREDENTIALS":
      case "invalid-credential":
      case "wrong-password":
        return L10n.get.lib.signInPageErrorInvalidCredentials;
      case "operation-not-allowed":
        return L10n.get.lib.signInPageErrorOperationNotAllowed;
      default:
        return L10n.get.lib.inputUnknownError(code);
    }
  }
}

class SignInPageInfo {
  /// If null, defaults to [AdairFlutterLibAppConfig.signInLogo].
  final Widget? logo;

  /// Called after sign in, if not null. Return an error string to stop the
  /// sign in. The returned value is shown to the user. Return null to signal a
  /// successful verification.
  final Future<String?> Function()? postSignInVerification;

  /// Called instead of [FirebaseAuthWrapper.sendPasswordResetEmail] when
  /// set, allowing apps to route the reset-password flow through custom
  /// backend logic (e.g. a tenant-aware Cloud Function).
  final Future<void> Function(String email)? sendPasswordResetEmail;

  SignInPageInfo({
    this.logo,
    this.postSignInVerification,
    this.sendPasswordResetEmail,
  });
}

class _ResetPasswordDialog extends StatefulWidget {
  final String initialEmail;
  final Future<void> Function(String email)? sendPasswordResetEmail;

  const _ResetPasswordDialog({
    required this.initialEmail,
    this.sendPasswordResetEmail,
  });

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  static const double _maxWidth = 400;

  late final _emailController = EmailInputController(
    editingController: TextEditingController(text: widget.initialEmail),
    required: true,
  );
  final _log = Log("ResetPasswordDialog");

  var _isSent = false;
  var _isSending = false;
  var _error = "";

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      title: Text(L10n.get.lib.signInPageResetPasswordDialogTitle),
      content: _isSent ? _buildConfirmation() : _buildInput(context),
      actions: _isSent ? _buildSentActions() : _buildInputActions(context),
    );
  }

  Widget _buildConfirmation() {
    return Text(L10n.get.lib.signInPageResetPasswordConfirmation);
  }

  Widget _buildInput(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDialogMessage(context),
        _buildEmailField(context),
        _buildError(context),
      ],
    );
  }

  Widget _buildDialogMessage(BuildContext context) {
    return Padding(
      padding: insetsBottomDefault,
      child: Text(L10n.get.lib.signInPageResetPasswordDialogMessage),
    );
  }

  Widget _buildEmailField(BuildContext context) {
    return TextInput.email(
      context,
      controller: _emailController,
      hideMaxLength: true,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildError(BuildContext context) {
    return Padding(
      padding: insetsTopSmall,
      child: ErrorText(error: _error),
    );
  }

  List<Widget> _buildSentActions() {
    return [DialogButton(label: L10n.get.lib.ok)];
  }

  List<Widget> _buildInputActions(BuildContext context) {
    return [
      _isSending ? Loading.minimized() : const SizedBox(),
      DialogButton(label: L10n.get.lib.cancel),
      DialogButton(
        label: L10n.get.lib.signInPageResetPasswordDialogAction,
        popsOnTap: false,
        isEnabled: _emailController.isValid(context) && !_isSending,
        onTap: _sendReset,
      ),
    ];
  }

  Future<void> _sendReset() async {
    setState(() {
      _isSending = true;
      _error = "";
    });

    var isSent = false;
    var error = "";

    try {
      final email = _emailController.editingController.text;
      await (widget.sendPasswordResetEmail?.call(email) ??
          FirebaseAuthWrapper.get.sendPasswordResetEmail(email: email));
      isSent = true;
    } on FirebaseAuthException catch (e) {
      error = L10n.get.lib.inputUnknownError(e.code);
    } on FirebaseFunctionsException catch (e) {
      // Not logged here; the owner of widget.sendPasswordResetEmail logs
      // function failures before rethrowing.
      error = e.code == "unavailable"
          ? L10n.get.lib.signInPageResetPasswordUnavailableError
          : L10n.get.lib.inputErrorWithDetails(
              e.message == null ? e.code : e.message!,
            );
    } catch (e, stackTrace) {
      _log.e(e, stackTrace: stackTrace, reason: "Sending password reset email");
      error = L10n.get.lib.signInPageErrorGeneric;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSent = isSent;
      _isSending = false;
      _error = error;
    });
  }
}
