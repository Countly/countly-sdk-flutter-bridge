@TestOn('vm')
library crash_filter_test;

import 'dart:convert';
import 'dart:ui';

import 'package:countly_flutter/countly_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'config_test_utils.dart';

/// The 'logException' calls the Dart side hands the platform, each with its decoded arguments.
final List<List<dynamic>> sentCrashes = <List<dynamic>>[];

/// What the crash filter does for the current test. Without one, it keeps every crash unchanged.
bool Function(CrashData crash)? filterBehaviour;

/// Every crash the filter was called with, copied when it was called.
final List<Map<String, Object>> filtered = <Map<String, Object>>[];

/// Records the 'logException' calls the Dart side makes from now on.
void recordPlatformCalls() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('countly_flutter'), (MethodCall call) async {
    if (call.method == 'logException') {
      sentCrashes.add(jsonDecode((call.arguments as Map<Object?, Object?>)['data'] as String) as List<dynamic>);
    }
    return null;
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, dynamic> sentConfig;
  late bool Function(Object, StackTrace)? platformErrorHandler;
  late CountlyConfig config;

  setUpAll(() async {
    config = CountlyConfig('https://example.com', 'app_key')
      ..enableCrashReporting()
      ..setGlobalCrashFilterCallback((CrashData crash) {
        filtered.add(<String, Object>{'stackTrace': crash.stackTrace, 'crashSegmentation': Map<String, Object>.of(crash.crashSegmentation), 'fatal': crash.fatal});
        return filterBehaviour?.call(crash) ?? false;
      });

    sentConfig = await initConfigSentFor(config);
    platformErrorHandler = PlatformDispatcher.instance.onError;
    recordPlatformCalls();
  });

  setUp(() {
    sentCrashes.clear();
    filtered.clear();
    filterBehaviour = null;
  });

  test('the config returns the crash filter it was given and init sends nothing for it to the platform', () {
    expect(config.globalCrashFilterCallback, isNotNull);
    expect(sentConfig.keys.where((String key) => key.toLowerCase().contains('filter')), isEmpty);
  });

  test('a crash the filter keeps unchanged is sent as it was recorded', () async {
    await Countly.logException('StateError: boom\n#0 main', true, <String, Object>{'screen': 'home', 'count': 3});

    expect(filtered, <Map<String, Object>>[
      <String, Object>{
        'stackTrace': 'StateError: boom\n#0 main',
        'crashSegmentation': <String, Object>{'screen': 'home', 'count': 3},
        'fatal': false,
      },
    ]);
    expect(sentCrashes, <List<dynamic>>[
      <dynamic>['StateError: boom\n#0 main', 'true', 'screen', 'home', 'count', '3'],
    ]);
  });

  test('a fatal crash without segmentation reaches the filter as fatal with an empty segmentation', () async {
    await Countly.logException('fatal error', false);

    expect(filtered, <Map<String, Object>>[
      <String, Object>{'stackTrace': 'fatal error', 'crashSegmentation': <String, Object>{}, 'fatal': true},
    ]);
    expect(sentCrashes, <List<dynamic>>[
      <dynamic>['fatal error', 'false'],
    ]);
  });

  test('a crash the filter drops is not sent', () async {
    filterBehaviour = (CrashData crash) => crash.stackTrace.contains('SocketException');

    final String? result = await Countly.logException('SocketException: connection reset', true);
    await Countly.logException('FormatException: bad input', true);

    expect(result, 'logException, the crash filter dropped the crash');
    expect(filtered.length, 2);
    expect(sentCrashes, <List<dynamic>>[
      <dynamic>['FormatException: bad input', 'true'],
    ]);
  });

  test('the stack trace, segmentation and fatal flag the filter changes are what is sent', () async {
    filterBehaviour = (CrashData crash) {
      crash.stackTrace = crash.stackTrace.replaceAll('user@example.com', '<email>');
      crash.crashSegmentation.remove('token');
      crash.crashSegmentation['filtered'] = true;
      crash.fatal = true;
      return false;
    };
    final Map<String, Object> segmentation = <String, Object>{'token': 'secret', 'screen': 'login'};

    await Countly.logException('Exception: no account for user@example.com', true, segmentation);

    expect(sentCrashes, <List<dynamic>>[
      <dynamic>['Exception: no account for <email>', 'false', 'screen', 'login', 'filtered', 'true'],
    ]);
    expect(segmentation, <String, Object>{'token': 'secret', 'screen': 'login'}, reason: 'the map the app passed stays as it was');
  });

  test('a segmentation map the filter replaces is what is sent', () async {
    filterBehaviour = (CrashData crash) {
      crash.crashSegmentation = <String, Object>{'replaced': 1};
      return false;
    };

    await Countly.logException('error', true, <String, Object>{'old': 'value'});

    expect(sentCrashes, <List<dynamic>>[
      <dynamic>['error', 'true', 'replaced', '1'],
    ]);
  });

  test('a list in the segmentation the filter changes stays as it was in the app', () async {
    filterBehaviour = (CrashData crash) {
      (crash.crashSegmentation['tags'] as List<String>).clear();
      return false;
    };
    final List<String> tags = <String>['beta', 'eu'];

    await Countly.logException('error', true, <String, Object>{'tags': tags});

    expect(tags, <String>['beta', 'eu']);
    expect(sentCrashes, <List<dynamic>>[
      <dynamic>['error', 'true', 'tags', '[]'],
    ]);
  });

  test('a filter that throws drops the crash and does not break the call', () async {
    filterBehaviour = (CrashData crash) {
      crash.stackTrace = 'half edited';
      throw StateError('filter failure');
    };

    final String? result = await Countly.logException('no account for user@example.com', true, <String, Object>{'a': 'b'});

    expect(result, 'logException, the crash filter dropped the crash');
    expect(sentCrashes, isEmpty);
  });

  test('an error in work the filter started is not recorded as a crash', () async {
    filterBehaviour = (CrashData crash) {
      Future<void>.delayed(Duration.zero, () => throw StateError('upload failed'));
      return false;
    };

    // An error that leaves the filter's own zone would fail this test as uncaught.
    await Countly.logException('error', true);
    await pumpEventQueue();

    expect(filtered.length, 1);
    expect(sentCrashes.length, 1);
  });

  test('a crash that work of the filter records later is sent without calling the filter again', () async {
    filterBehaviour = (CrashData crash) {
      Future<void>.delayed(Duration.zero, () => Countly.logException('upload failed', true));
      return true;
    };

    await Countly.logException('outer error', true);
    await pumpEventQueue();

    expect(filtered.map((Map<String, Object> crash) => crash['stackTrace']), <String>['outer error']);
    expect(sentCrashes, <List<dynamic>>[
      <dynamic>['upload failed', 'true'],
    ]);
  });

  test('a crash the filter records itself is sent without calling the filter again', () async {
    filterBehaviour = (CrashData crash) {
      Countly.logException('recorded inside the filter', true);
      return true;
    };

    await Countly.logException('outer error', true);
    await pumpEventQueue();

    expect(filtered.map((Map<String, Object> crash) => crash['stackTrace']), <String>['outer error']);
    expect(sentCrashes, <List<dynamic>>[
      <dynamic>['recorded inside the filter', 'true'],
    ]);
  });

  test('errors reported with logExceptionManual and logExceptionEx go through the filter', () async {
    filterBehaviour = (CrashData crash) => crash.stackTrace.startsWith('drop me');

    await Countly.logExceptionManual('drop me', true, stacktrace: StackTrace.fromString('#0 a'));
    await Countly.logExceptionEx(Exception('keep me'), false, stacktrace: StackTrace.fromString('#0 b'), segmentation: <String, Object>{'k': 'v'});

    expect(filtered.map((Map<String, Object> crash) => crash['stackTrace']), <String>['drop me\n#0 a', 'Exception: keep me\n#0 b']);
    expect(sentCrashes, <List<dynamic>>[
      <dynamic>['Exception: keep me\n#0 b', 'false', 'k', 'v'],
    ]);
  });

  test('Dart errors recorded automatically go through the filter', () async {
    filterBehaviour = (CrashData crash) => crash.stackTrace.contains('ignored async error');

    await Countly.recordDartError(StateError('ignored async error'), StackTrace.fromString('#0 tap'));
    platformErrorHandler!(StateError('kept async error'), StackTrace.fromString('#0 timer'));
    await pumpEventQueue();

    expect(filtered, <Map<String, Object>>[
      <String, Object>{'stackTrace': 'Bad state: ignored async error\n#0 tap', 'crashSegmentation': <String, Object>{}, 'fatal': false},
      <String, Object>{'stackTrace': 'Bad state: kept async error\n#0 timer', 'crashSegmentation': <String, Object>{}, 'fatal': false},
    ]);
    expect(sentCrashes, <List<dynamic>>[
      <dynamic>['Bad state: kept async error\n#0 timer', 'true'],
    ]);
  });

  test('a second initWithConfig leaves the filter as it is', () async {
    await Countly.initWithConfig(CountlyConfig('https://example.com', 'app_key'));

    await Countly.logException('error', true);

    expect(filtered.length, 1);
  });

  // Last, as it stops the SDK.
  test('the filter is not called for a crash recorded while the SDK is stopped', () async {
    await Countly.instance.halt();

    expect(await Countly.logException('stopped', true), '"initWithConfig" must be called before "logException"');
    expect(filtered, isEmpty);
    expect(sentCrashes, isEmpty);
  });
}
