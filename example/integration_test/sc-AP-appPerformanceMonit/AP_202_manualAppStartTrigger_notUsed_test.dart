import 'package:countly_flutter/countly_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import '../utils.dart';

/// This tests goal is to check if app load time is tracked correctly with enableAppStartTimeTracking and enableManualAppLoadedTrigger
/// No requests should be sent without the manual trigger
void main() {

  patrolTest('Check manual app load time without trigger', (PatrolIntegrationTester $) async {
    final WidgetTester tester = $.tester;
    CountlyConfig config = CountlyConfig(SERVER_URL, APP_KEY).setLoggingEnabled(true);
    config.apm.enableAppStartTimeTracking().enableManualAppLoadedTrigger();
    await Countly.initWithConfig(config);

    // wait for 2 seconds.
    print('Waiting for 2 seconds...');
    await tester.pump(Duration(seconds: 2));

    // no request should be sent
    List<String> apmReqs = await getAndPrintWantedElementsWithParamFromAllQueues('apm');
    expect(apmReqs.length, 0);
  });
}
