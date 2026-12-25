import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/utils/error_text.dart';

final _request = RequestOptions(path: '/test');

ServiceException _dio(DioExceptionType type) =>
    ServiceExceptionFactory.fromDioException(
      DioException(requestOptions: _request, type: type),
    );

ServiceException _http(int statusCode, [Map<String, dynamic>? body]) =>
    ServiceExceptionFactory.fromDioException(
      DioException.badResponse(
        statusCode: statusCode,
        requestOptions: _request,
        response: Response<dynamic>(
          requestOptions: _request,
          statusCode: statusCode,
          data: body,
        ),
      ),
    );

/// A reply with `successful: false`, which the backend sends with status 200.
ServiceException _refusal(int? code) =>
    ServiceExceptionFactory.fromApiResponse('server text', code, 200);

void main() {
  const timeout = (
    en: 'The server took too long to respond. Please try again.',
    zh: '服务器响应超时，请重试。',
  );
  const noConnection = (
    en: 'No connection. Please check your internet connection.',
    zh: '无法连接网络，请检查网络连接。',
  );
  const server = (
    en: 'The server has a problem. Please try again later.',
    zh: '服务器出现问题，请稍后再试。',
  );
  const signIn = (en: 'Please sign in again.', zh: '请重新登录。');
  const freeWordLimit = (
    en: 'You have reached the free plan limit for saved words.',
    zh: '已达到免费方案的单词保存上限。',
  );
  const tooManyRequests = (
    en: 'Too many requests. Please try again later.',
    zh: '请求过于频繁，请稍后再试。',
  );
  const tooManySignIns = (
    en: 'Too many failed sign-in attempts. Please try again later.',
    zh: '登录失败次数过多，请稍后再试。',
  );
  const serverText = (en: 'server text', zh: 'server text');
  const general = (
    en: 'Something went wrong. Please try again.',
    zh: '出了点问题，请重试。',
  );

  final cases = <String, (Object?, ({String en, String zh}))>{
    'connect timeout': (_dio(DioExceptionType.connectionTimeout), timeout),
    'send timeout': (_dio(DioExceptionType.sendTimeout), timeout),
    'receive timeout': (_dio(DioExceptionType.receiveTimeout), timeout),
    'no connection': (_dio(DioExceptionType.connectionError), noConnection),
    'HTTP 500': (_http(500), server),
    'HTTP 503': (_http(503), server),
    'HTTP 401': (_http(401), signIn),
    'HTTP 403': (_http(403), general),
    'code 42901': (_refusal(42901), freeWordLimit),
    'code 42901 in an HTTP 429 body': (
      _http(429, {'message': 'server text', 'errorCode': 42901}),
      freeWordLimit,
    ),
    'code 42903': (_refusal(42903), tooManyRequests),
    'code 42904': (_refusal(42904), tooManyRequests),
    'code 42905': (_refusal(42905), tooManyRequests),
    'code 42906': (_refusal(42906), tooManySignIns),
    'an unlisted code': (_refusal(40001), serverText),
    'no code': (_refusal(null), serverText),
    'a cancelled request': (_dio(DioExceptionType.cancel), general),
    'a bad certificate': (_dio(DioExceptionType.badCertificate), general),
    'an unreadable reply': (
      ServiceExceptionFactory.fromException(const FormatException('bad json')),
      general,
    ),
    'an error of another type': (StateError('internal detail'), general),
    'no error object': (null, general),
  };

  for (final MapEntry(key: name, value: (error, text)) in cases.entries) {
    test(name, () {
      expect(
        errorText(lookupAppLocalizations(const Locale('en')), error),
        text.en,
      );
      expect(
        errorText(lookupAppLocalizations(const Locale('zh')), error),
        text.zh,
      );
    });
  }
}
