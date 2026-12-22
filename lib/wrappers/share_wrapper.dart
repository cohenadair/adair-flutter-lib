import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

class ShareWrapper {
  static var _instance = ShareWrapper._();

  static ShareWrapper get get => _instance;

  @visibleForTesting
  static void set(ShareWrapper wrapper) => _instance = wrapper;

  @visibleForTesting
  static void reset() => _instance = ShareWrapper._();

  ShareWrapper._();

  Future<ShareResult> share(ShareParams params) {
    return SharePlus.instance.share(params);
  }
}
