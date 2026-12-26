import 'package:new_words/apis/entitlement_api.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/entities/subscription_status.dart';
import 'package:new_words/utils/app_logger.dart';
import 'package:new_words/utils/app_logger_interface.dart';

/// Business-layer access to backend-authoritative entitlements.
class EntitlementService extends BaseService {
  final EntitlementApi _entitlementApi;
  final AppLoggerInterface _logger;

  EntitlementService({
    required EntitlementApi entitlementApi,
    AppLoggerInterface? logger,
  })  : _entitlementApi = entitlementApi,
        _logger = logger ?? AppLogger.instance;

  Future<EntitlementStatus> getStatus() async {
    try {
      return processResponse(await _entitlementApi.getStatus());
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      _logger.e('EntitlementService: failed to load status: $error');
      throw error;
    }
  }

  Future<EntitlementStatus> verifyApple(String transactionId) async {
    try {
      return processResponse(await _entitlementApi.verifyApple(transactionId));
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      _logger.e('EntitlementService: failed to verify Apple transaction: $error');
      throw error;
    }
  }

  Future<EntitlementStatus> verifyGoogle(String purchaseToken) async {
    try {
      return processResponse(await _entitlementApi.verifyGoogle(purchaseToken));
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      _logger.e('EntitlementService: failed to verify Google purchase: $error');
      throw error;
    }
  }
}
