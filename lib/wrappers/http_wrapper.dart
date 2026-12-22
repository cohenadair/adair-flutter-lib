import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class HttpWrapper {
  static var _instance = HttpWrapper._();

  static HttpWrapper get get => _instance;

  @visibleForTesting
  static void set(HttpWrapper wrapper) => _instance = wrapper;

  @visibleForTesting
  static void reset() => _instance = HttpWrapper._();

  HttpWrapper._();

  http.Client newClient() => http.Client();

  Future<http.Response> httpGet(Uri url, {Map<String, String>? headers}) {
    return http.get(url, headers: headers);
  }

  Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) {
    return http.post(url, headers: headers, body: body, encoding: encoding);
  }

  Future<http.Response> put(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) {
    return http.put(url, headers: headers, body: body, encoding: encoding);
  }
}
