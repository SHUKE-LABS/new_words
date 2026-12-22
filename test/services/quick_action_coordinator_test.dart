import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/services/quick_action_coordinator.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:quick_actions/quick_actions.dart';

void main() {
  test(
    'iOS clears legacy dynamic items without duplicating the static action',
    () async {
      final client = _FakeQuickActionsClient();
      final coordinator = QuickActionCoordinator(
        client: client,
        platform: PlatformInfo.ios,
      );
      await coordinator.initialize();
      await coordinator.initialize('记生词');
      expect(client.initializeCalls, 1);
      expect(client.setShortcutItemsCalls, 1);
      expect(client.shortcutItems, isEmpty);
    },
  );

  test('registers one localized shortcut and refreshes its title', () async {
    final client = _FakeQuickActionsClient();
    final coordinator = QuickActionCoordinator(
      client: client,
      platform: PlatformInfo.android,
    );

    await coordinator.initialize();
    expect(client.setShortcutItemsCalls, 0);
    await coordinator.initialize('记生词');
    await coordinator.initialize('Add Word');

    expect(client.initializeCalls, 1);
    expect(client.shortcutItems, hasLength(1));
    expect(client.shortcutItems.single.type, addWordQuickActionType);
    expect(client.shortcutItems.single.localizedTitle, 'Add Word');
    expect(client.setShortcutItemsCalls, 2);
  });

  test('unsupported platforms never call the native client', () async {
    final client = _FakeQuickActionsClient();
    final coordinator = QuickActionCoordinator(
      client: client,
      platform: PlatformInfo.web,
    );

    await coordinator.initialize('Add Word');

    expect(client.initializeCalls, 0);
    expect(client.setShortcutItemsCalls, 0);
  });

  test('defers a cold action until auth and MainMenu are ready', () async {
    final coordinator = QuickActionCoordinator(platform: PlatformInfo.android);
    var openCalls = 0;

    coordinator.handleAction(addWordQuickActionType);
    coordinator.updateAuthState(initialized: false, authenticated: false);
    coordinator.updateAuthState(initialized: true, authenticated: true);
    expect(openCalls, 0);

    coordinator.registerMainMenu(() async {
      openCalls++;
    });
    await _settleAsyncWork();

    expect(openCalls, 1);
  });

  test('coalesces duplicate actions while the dialog is in flight', () async {
    final coordinator = QuickActionCoordinator(platform: PlatformInfo.android);
    final deliveryFinished = Completer<void>();
    var openCalls = 0;

    coordinator.updateAuthState(initialized: true, authenticated: true);
    coordinator.registerMainMenu(() async {
      openCalls++;
      await deliveryFinished.future;
    });

    coordinator.handleAction(addWordQuickActionType);
    coordinator.handleAction(addWordQuickActionType);
    await _settleAsyncWork();
    expect(openCalls, 1);

    deliveryFinished.complete();
    await _settleAsyncWork();
  });

  test(
    'drops actions delivered after sign-out and does not replay them',
    () async {
      final coordinator = QuickActionCoordinator(
        platform: PlatformInfo.android,
      );
      var openCalls = 0;

      coordinator.updateAuthState(initialized: true, authenticated: false);
      coordinator.handleAction(addWordQuickActionType);
      coordinator.registerMainMenu(() async {
        openCalls++;
      });
      await _settleAsyncWork();

      coordinator.updateAuthState(initialized: true, authenticated: true);
      await _settleAsyncWork();

      expect(openCalls, 0);
    },
  );

  test('ignores unknown actions and an unregistered MainMenu', () async {
    final coordinator = QuickActionCoordinator(platform: PlatformInfo.android);
    var openCalls = 0;
    Future<void> callback() async {
      openCalls++;
    }

    coordinator.updateAuthState(initialized: true, authenticated: true);
    coordinator.registerMainMenu(callback);
    coordinator.unregisterMainMenu(callback);
    coordinator.handleAction('not-add-word');
    coordinator.handleAction(addWordQuickActionType);
    await _settleAsyncWork();

    expect(openCalls, 0);
  });
}

Future<void> _settleAsyncWork() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

class _FakeQuickActionsClient implements QuickActionsClient {
  int initializeCalls = 0;
  int setShortcutItemsCalls = 0;
  List<ShortcutItem> shortcutItems = const [];

  @override
  Future<void> initialize(void Function(String type) handler) async {
    initializeCalls++;
  }

  @override
  Future<void> setShortcutItems(List<ShortcutItem> items) async {
    setShortcutItemsCalls++;
    shortcutItems = items;
  }
}
