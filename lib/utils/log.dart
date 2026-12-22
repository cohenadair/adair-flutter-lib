import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:quiver/strings.dart';

import '../adair_flutter_lib_app_config.dart';
import '../wrappers/crashlytics_wrapper.dart';

class Log {
  static const _logFileUri = "package:adair_flutter_lib/utils/log.dart";

  final String _className;
  final bool _isDebug;

  const Log(this._className, {bool isDebug = kDebugMode}) : _isDebug = isDebug;

  String get _prefix =>
      "${AdairFlutterLibAppConfig.get.logPrefix}-$_className: ";

  void d(String msg) {
    _log("D/$_prefix$msg");
  }

  void e(
    Object exception, {
    String? reason,
    StackTrace? stackTrace,
    bool fatal = false,
  }) {
    _log(
      reason == null ? null : "E/$_prefix$reason",
      exception: exception,
      stackTrace: stackTrace,
      fatal: fatal,
    );
  }

  void w(String msg) {
    _log("W/$_prefix$msg");
  }

  /// Does [work] and measures performance in milliseconds. If [work] takes
  /// longer than [msThreshold] to finish, an error is logged, otherwise only
  /// a debug message is logged.
  ///
  /// If set, the result of [describe] is included in the logged message to
  /// provide context, such as the amount of data processed. [describe] is
  /// passed the result of [work], and is not included in the measured time.
  ///
  /// The value of [work] is returned. See [async] to measure asynchronous work.
  T sync<T>(
    String tag,
    int msThreshold,
    T Function() work, {
    String Function(T result)? describe,
  }) {
    var stopwatch = Stopwatch()..start();
    var result = work();
    stopwatch.stop();
    _logElapsed(tag, stopwatch, msThreshold, result, describe: describe);
    return result;
  }

  /// Does [work] and measures performance in milliseconds. See [sync] for
  /// details on [msThreshold] and [describe].
  ///
  /// The value of [work] is returned. See [sync] to measure synchronous work.
  Future<T> async<T>(
    String tag,
    int msThreshold,
    Future<T> work, {
    String Function(T result)? describe,
  }) async {
    var stopwatch = Stopwatch()..start();
    var result = await work;
    stopwatch.stop();
    _logElapsed(tag, stopwatch, msThreshold, result, describe: describe);
    return result;
  }

  void _logElapsed<T>(
    String tag,
    Stopwatch watch,
    int msThreshold,
    T result, {
    required String Function(T result)? describe,
  }) {
    var elapsed = watch.elapsed.inMilliseconds;
    var details = [
      "${elapsed}ms",
      "threshold ${msThreshold}ms",
      if (describe != null) describe(result),
    ].join(", ");

    if (elapsed > msThreshold) {
      e(
        TimeoutException(
          "$tag ($details) exceeded run threshold",
          Duration(milliseconds: msThreshold),
        ),
      );
    } else {
      d("$tag ($details) within run threshold");
    }
  }

  /// Handles the log message. In release builds, logs are sent to Firebase
  /// Crashlytics. Note that the [fatal] argument doesn't actually crash the
  /// app; it just displays the error as a fatal error in the Crashlytics web
  /// portal.
  void _log(
    String? msg, {
    Object? exception,
    StackTrace? stackTrace,
    bool fatal = false,
  }) {
    if (_isDebug) {
      if (isNotEmpty(msg) && exception != null) {
        // ignore: avoid_print
        print("$msg ($exception)");
      } else if (isNotEmpty(msg)) {
        // ignore: avoid_print
        print(msg);
      } else if (exception != null) {
        // ignore: avoid_print
        print("E/$_prefix$exception");
      }

      if (stackTrace != null) {
        // ignore: avoid_print
        print(stackTrace);
      }

      // Don't engage Crashlytics at all if we're on a debug build. Even if
      // crash reporting is off, Crashlytics queues crashes to be sent later.
      return;
    }

    try {
      if (exception == null) {
        assert(msg != null);
        CrashlyticsWrapper.get.log(msg!);
      } else {
        CrashlyticsWrapper.get.recordError(
          exception,
          stackTrace ?? _callerStackTrace(),
          reason: msg,
          fatal: fatal,
        );
      }
    } catch (error) {
      // Logging must never break the caller. This happens, for example, when
      // logging from a background isolate, where Firebase isn't initialized.
      // Crashlytics isn't available, so printing is the only option.
      // ignore: avoid_print
      print("E/${_prefix}Failed to send log to Crashlytics: $error; msg=$msg");
    }
  }

  /// Returns the current stack trace, without [Log]'s own frames. Crashlytics
  /// groups issues by the top app frame, so without trimming, every error
  /// logged without a stack trace would be grouped into a single issue.
  ///
  /// The VM stack trace format is preserved, since that's what Crashlytics
  /// parses.
  StackTrace _callerStackTrace() {
    return StackTrace.fromString(
      StackTrace.current
          .toString()
          .split("\n")
          .skipWhile((line) => line.contains(_logFileUri))
          .join("\n"),
    );
  }
}
