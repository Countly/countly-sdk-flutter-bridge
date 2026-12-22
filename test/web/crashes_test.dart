@TestOn('browser')
library crashes_test;

import 'dart:convert';

import 'package:countly_flutter/countly_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'web_test_utils.dart';

/// Every crash report in the request queue, decoded.
Future<List<Map<String, dynamic>>> queuedCrashes() async {
  return (await requestsWith('crash')).map((Map<String, dynamic> request) => jsonDecode(request['crash'] as String) as Map<String, dynamic>).toList();
}

void main() {
  setUpWebPlugin();

  // Runs first, as the Web SDK keeps the segmentation of the first track_errors call on a page.
  test('Handled exceptions carry the crash logs, and the custom crash segment below their own segmentation', () async {
    await Countly.initWithConfig(testConfig()
      ..enableCrashReporting()
      ..setCustomCrashSegment({'build': 'ci', 'screen': 'unknown'}));

    await Countly.addCrashLog('opened the cart');
    await Countly.addCrashLog('tapped pay');
    await Countly.logException('StateError: payment failed\n#0 pay (cart.dart:12)', true, {'screen': 'cart'});
    await Countly.logException('StateError: refund failed', false);
    await waitForHeartbeat();

    final List<Map<String, dynamic>> crashes = await queuedCrashes();
    expect(crashes, hasLength(2));
    expect(crashes[0]['_nonfatal'], isTrue);
    expect(crashes[0]['_error'], contains('payment failed'));
    expect(crashes[0]['_custom'], {'build': 'ci', 'screen': 'cart'});
    expect(crashes[0]['_logs'], contains('opened the cart'));
    expect(crashes[0]['_logs'], contains('tapped pay'));
    expect(crashes[1]['_nonfatal'], isFalse);
    expect(crashes[1]['_error'], contains('refund failed'));
    expect(crashes[1]['_custom'], {'build': 'ci', 'screen': 'unknown'});
  });

  test('throwNativeException raises an error that unhandled crash reporting records as fatal', () async {
    await Countly.initWithConfig(testConfig()..enableCrashReporting());

    await Countly.throwNativeException();
    await waitForHeartbeat();

    final Map<String, dynamic> crash = (await queuedCrashes()).single;
    expect(crash['_nonfatal'], isFalse);
    expect(crash['_error'], contains('A test crash requested through Countly.throwNativeException'));
  });

  test('A custom crash segment in the config turns on unhandled crash reporting, as the Web SDK takes the segmentation with it', () async {
    await Countly.initWithConfig(testConfig()..setCustomCrashSegment({'build': 'ci'}));

    await Countly.throwNativeException();
    await waitForHeartbeat();

    expect((await queuedCrashes()).single['_nonfatal'], isFalse);
  });

  test('The crash filter drops crashes and changes the crash report the Web SDK queues', () async {
    await Countly.initWithConfig(testConfig()
      ..setGlobalCrashFilterCallback((CrashData crash) {
        if (crash.stackTrace.contains('ignored')) {
          return true;
        }
        crash.stackTrace = crash.stackTrace.replaceAll('user@example.com', '<email>');
        crash.crashSegmentation['filtered'] = 'yes';
        crash.fatal = true;
        return false;
      }));

    await Countly.logException('SocketException: ignored', true);
    await Countly.logException('StateError: no account for user@example.com', true, {'screen': 'login'});
    await waitForHeartbeat();

    final Map<String, dynamic> crash = (await queuedCrashes()).single;
    expect(crash['_error'], contains('StateError: no account for <email>'));
    expect(crash['_error'], isNot(contains('user@example.com')));
    expect(crash['_nonfatal'], isFalse);
    expect(crash['_custom'], {'screen': 'login', 'filtered': 'yes'});
  });

  test('The crash filter gets the errors the Web SDK catches itself, and each logged crash once', () async {
    final List<String> seen = [];
    await Countly.initWithConfig(testConfig()
      ..enableCrashReporting()
      ..setGlobalCrashFilterCallback((CrashData crash) {
        seen.add('${crash.fatal} ${crash.stackTrace.split('\n').first}');
        crash.stackTrace = crash.stackTrace.replaceAll('throwNativeException', '<removed>');
        crash.crashSegmentation['filtered'] = 'yes';
        return crash.stackTrace.contains('ignored');
      }));

    await Countly.throwNativeException();
    await Countly.logException('ignored', true);
    await Countly.logException('kept', true);
    await waitForHeartbeat();

    expect(seen, [contains('A test crash requested through Countly.throwNativeException'), 'false ignored', 'false kept']);
    expect(seen.first, startsWith('true '));
    final List<Map<String, dynamic>> crashes = await queuedCrashes();
    expect(crashes, hasLength(2));
    expect(crashes[0]['_error'], contains('A test crash requested through Countly.<removed>'));
    expect(crashes[0]['_custom'], containsPair('filtered', 'yes'));
    expect(crashes[0]['_nonfatal'], isFalse);
    expect(jsonEncode(crashes[0]), isNot(contains('throwNativeException')), reason: 'the title of the error is cleaned too');
    expect(crashes[1]['_error'], contains('kept'));
  });

  test('A crash filter that throws drops the errors the Web SDK catches itself', () async {
    await Countly.initWithConfig(testConfig()
      ..enableCrashReporting()
      ..setGlobalCrashFilterCallback((CrashData crash) => throw StateError('filter failure')));

    await Countly.throwNativeException();
    await waitForHeartbeat();

    expect(await queuedCrashes(), isEmpty);
  });
}
