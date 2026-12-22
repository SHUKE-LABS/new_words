import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:quick_actions/quick_actions.dart';

/// The launcher action used to open the add-word dialog.
const String addWordQuickActionType = 'add_word';

/// The small part of [QuickActions] used by the app.
///
/// Keeping the plugin behind this seam lets the action lifecycle be tested
/// without a native launcher or method channel.
abstract interface class QuickActionsClient {
  Future<void> initialize(void Function(String type) handler);

  Future<void> setShortcutItems(List<ShortcutItem> items);
}

/// Production adapter for the federated quick-actions plugin.
class PluginQuickActionsClient implements QuickActionsClient {
  const PluginQuickActionsClient([this._quickActions = const QuickActions()]);

  final QuickActions _quickActions;

  @override
  Future<void> initialize(void Function(String type) handler) {
    return _quickActions.initialize(handler);
  }

  @override
  Future<void> setShortcutItems(List<ShortcutItem> items) {
    return _quickActions.setShortcutItems(items);
  }
}

/// Coordinates launcher actions with authentication and the authenticated
/// MainMenu route.
///
/// The native plugin can deliver a cold-start action before authentication or
/// navigation has settled. That action is held only while auth is unresolved;
/// an already-resolved signed-out session drops it. Once a MainMenu callback
/// is registered, one action opens one dialog. Signals received while that
/// dialog is open are coalesced so they cannot stack dialogs.
class QuickActionCoordinator {
  QuickActionCoordinator({
    QuickActionsClient? client,
    PlatformInfo platform = PlatformInfo.current,
  }) : _client = client ?? const PluginQuickActionsClient(),
       _platform = platform;

  final QuickActionsClient _client;
  final PlatformInfo _platform;

  bool? _isAuthenticated;
  bool _pendingAddWord = false;
  bool _deliveryInProgress = false;
  Future<void> Function()? _openAddWord;
  Future<void>? _initialization;
  String? _shortcutTitle;
  String? _registeredShortcutTitle;

  bool get isSupported => _platform.isAndroid || _platform.isIOS;

  /// Connects the callback before startup awaits and publishes Android's
  /// shortcut once localizations are available. iOS uses Info.plist instead.
  ///
  /// Repeated calls are safe and refresh the native label after a locale
  /// change. Unsupported platforms return before touching the plugin.
  Future<void> initialize([String? localizedTitle]) async {
    if (!isSupported) return;
    if (localizedTitle != null) _shortcutTitle = localizedTitle;

    try {
      _initialization ??= _initializeClient();
      await _initialization;
      if (_platform.isIOS || localizedTitle == null) return;
      final title = _shortcutTitle;
      if (title == null || title == _registeredShortcutTitle) return;

      await _client.setShortcutItems([
        ShortcutItem(type: addWordQuickActionType, localizedTitle: title),
      ]);
      _registeredShortcutTitle = title;
    } catch (error, stackTrace) {
      debugPrint('Quick action initialization failed: $error\n$stackTrace');
    }
  }

  Future<void> _initializeClient() async {
    await _client.initialize(handleAction);
    if (_platform.isIOS) await _client.setShortcutItems(const []);
  }

  /// Updates whether an authenticated MainMenu may receive an action.
  ///
  /// `initialized: false` keeps a cold action pending. Once auth has settled
  /// signed-out, pending work is deliberately discarded.
  void updateAuthState({
    required bool initialized,
    required bool authenticated,
  }) {
    if (!initialized) {
      _isAuthenticated = null;
      return;
    }

    _isAuthenticated = authenticated;
    if (!authenticated) {
      _pendingAddWord = false;
      return;
    }

    _deliverIfReady();
  }

  /// Registers the current MainMenu route as the one delivery target.
  void registerMainMenu(Future<void> Function() openAddWord) {
    _openAddWord = openAddWord;
    _deliverIfReady();
  }

  /// Removes a delivery target when MainMenu is replaced by LoginScreen or a
  /// different route.
  void unregisterMainMenu(Future<void> Function() openAddWord) {
    if (identical(_openAddWord, openAddWord)) {
      _openAddWord = null;
    }
  }

  /// Receives a native launcher callback. Public for focused lifecycle tests.
  void handleAction(String type) {
    if (type != addWordQuickActionType || _isAuthenticated == false) return;
    if (_pendingAddWord || _deliveryInProgress) return;

    _pendingAddWord = true;
    _deliverIfReady();
  }

  void _deliverIfReady() {
    if (!_pendingAddWord ||
        _isAuthenticated != true ||
        _openAddWord == null ||
        _deliveryInProgress) {
      return;
    }

    _pendingAddWord = false;
    _deliveryInProgress = true;
    unawaited(_deliver(_openAddWord!));
  }

  Future<void> _deliver(Future<void> Function() openAddWord) async {
    try {
      await openAddWord();
    } catch (error, stackTrace) {
      debugPrint('Quick action delivery failed: $error\n$stackTrace');
    } finally {
      _deliveryInProgress = false;
    }
  }
}
