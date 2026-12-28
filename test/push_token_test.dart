@TestOn('vm')
library push_token_test;

import 'dart:convert';

import 'package:countly_flutter/countly_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final List<MethodCall> calls = <MethodCall>[];

  /// The names of the calls the platform received, in order.
  List<String> methods() => calls.map((MethodCall call) => call.method).toList();

  /// The arguments the Dart side sent with the call at [index], or null when it sent none.
  List<dynamic>? argumentsOf(int index) {
    final Object? arguments = calls[index].arguments;
    if (arguments is Map && arguments['data'] is String) {
      return jsonDecode(arguments['data'] as String) as List<dynamic>;
    }
    return null;
  }

  /// Starts the SDK and forgets the init call.
  Future<void> startSdk() async {
    await Countly.initWithConfig(CountlyConfig('https://push.example.com', 'push_app_key'));
    calls.clear();
  }

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('countly_flutter'), (MethodCall call) async {
      calls.add(call);
      return call.method == 'init' ? 'initialized.' : '${call.method}: success';
    });
  });

  tearDown(() async {
    await Countly.instance.halt();
  });

  if (Countly.BUILDING_WITH_PUSH_DISABLED) {
    test('The no-push flavour refuses the push token calls', () async {
      await startSdk();
      expect(await Countly.onTokenRefresh('token'), contains('Push notification is disabled'));
      expect(await Countly.recordPushNotificationToken(), contains('Push notification is disabled'));
      expect(await Countly.clearPushNotificationToken(), contains('Push notification is disabled'));
      expect(calls, isEmpty);
    });
    return;
  }

  test('onTokenRefresh hands over the token as given with its provider, which is FCM unless told otherwise', () async {
    await startSdk();

    expect(await Countly.onTokenRefresh('fcm:token-1_A'), 'onTokenRefresh: success');
    await Countly.onTokenRefresh('fcm:token-2_B', MessagingProvider.FCM);
    await Countly.onTokenRefresh('hms token/3+C', MessagingProvider.HMS);

    expect(methods(), ['onTokenRefresh', 'onTokenRefresh', 'onTokenRefresh']);
    expect(argumentsOf(0), ['fcm:token-1_A', 'FCM']);
    expect(argumentsOf(1), ['fcm:token-2_B', 'FCM']);
    expect(argumentsOf(2), ['hms token/3+C', 'HMS']);
  });

  test('onTokenRefresh can listen to a stream of tokens', () async {
    await startSdk();

    await Stream<String>.fromIterable(<String>['first', 'second']).forEach(Countly.onTokenRefresh);

    expect(methods(), ['onTokenRefresh', 'onTokenRefresh']);
    expect(argumentsOf(0), ['first', 'FCM']);
    expect(argumentsOf(1), ['second', 'FCM']);
  });

  test('onTokenRefresh refuses an empty or blank token', () async {
    await startSdk();

    expect(await Countly.onTokenRefresh(''), 'Error : onTokenRefresh, token cannot be empty');
    expect(await Countly.onTokenRefresh('  \n', MessagingProvider.HMS), 'Error : onTokenRefresh, token cannot be empty');

    expect(calls, isEmpty);
  });

  test('recordPushNotificationToken and clearPushNotificationToken reach the platform without arguments', () async {
    await startSdk();

    expect(await Countly.recordPushNotificationToken(), 'recordPushNotificationToken: success');
    expect(await Countly.clearPushNotificationToken(), 'clearPushNotificationToken: success');

    expect(methods(), ['recordPushNotificationToken', 'clearPushNotificationToken']);
    expect(argumentsOf(0), isNull);
    expect(argumentsOf(1), isNull);
  });

  test('Before init and after halt, the push token calls are refused and nothing reaches the platform', () async {
    /// Makes every push token call and checks that each one names the missing init.
    Future<void> expectRefused() async {
      expect(await Countly.onTokenRefresh('token'), '"initWithConfig" must be called before "onTokenRefresh"');
      expect(await Countly.recordPushNotificationToken(), '"initWithConfig" must be called before "recordPushNotificationToken"');
      expect(await Countly.clearPushNotificationToken(), '"initWithConfig" must be called before "clearPushNotificationToken"');
    }

    await expectRefused();
    expect(calls, isEmpty);

    await startSdk();
    await Countly.instance.halt();
    await expectRefused();
    expect(methods(), ['halt']);
  });
}
