@TestOn('vm')
library crash_filter_relaunch_test;

import 'dart:convert';

import 'package:countly_flutter/countly_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// In its own file, as it needs a Dart side that never saw a config: a new Flutter engine that finds the native SDK
/// running already, which happens on Android when the app is opened again after the back button.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the crash filter works in a new Flutter engine although the native SDK is initialized already', () async {
    final List<String> sent = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('countly_flutter'), (MethodCall call) async {
      if (call.method == 'logException') {
        sent.add((jsonDecode((call.arguments as Map<Object?, Object?>)['data'] as String) as List<dynamic>).first as String);
      }
      return call.method == 'isInitialized' ? 'true' : null;
    });
    CountlyConfig config(String replacement) => CountlyConfig('https://example.com', 'app_key')
      ..setGlobalCrashFilterCallback((CrashData crash) {
        crash.stackTrace = crash.stackTrace.replaceAll('user@example.com', replacement);
        return false;
      });

    expect(await Countly.isInitialized(), isTrue);
    await Countly.initWithConfig(config('<email>'));
    await Countly.logException('no account for user@example.com', true);
    await Countly.initWithConfig(config('<second config>'));
    await Countly.logException('no account for user@example.com', true);

    expect(sent, <String>['no account for <email>', 'no account for <email>']);
  });
}
