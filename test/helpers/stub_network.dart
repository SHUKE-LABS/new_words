import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:dio/dio.dart';
import 'package:new_words/dio_client.dart';

typedef StubResponder = FutureOr<ResponseBody> Function(RequestOptions options);

/// Replaces the network below the real interceptor chain.
class StubAdapter implements HttpClientAdapter {
  StubAdapter(this._respond);

  final StubResponder _respond;
  final List<String> requestedPaths = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedPaths.add(options.path);
    return _respond(options);
  }

  @override
  void close({bool force = false}) {}
}

StubAdapter stubNetwork(StubResponder respond) {
  final adapter = StubAdapter(respond);
  DioClient.getInstance().httpClientAdapter = adapter;
  return adapter;
}

ResponseBody jsonResponse(Object? body, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

/// A successful answer in the API's envelope.
ResponseBody apiSuccess(Object? data) =>
    jsonResponse({'successful': true, 'data': data});

String tokenExpiringIn(Duration duration, {int userId = 123}) => JWT({
  'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier':
      '$userId',
}).sign(SecretKey('test-secret'), expiresIn: duration);
