import 'package:countly_flutter/countly_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import '../utils.dart';

/// 4.Check if enableTemporaryDeviceIDMode() sets the device ID correctly during init
void main() {
  patrolTest('4.Check if enableTemporaryDeviceIDMode() sets the device ID correctly during init', (PatrolIntegrationTester $) async {
    // Initialize the SDK
    CountlyConfig config = CountlyConfig(SERVER_URL, APP_KEY).setLoggingEnabled(true).enableTemporaryDeviceIDMode().setRequiresConsent(true);
    await Countly.initWithConfig(config);

    await testDeviceID(Countly.temporaryDeviceID);
    await testDeviceIDType(DeviceIdType.TEMPORARY_ID);
    // Get request and event queues from native side
    List<String> requestList = await getRequestQueue(); // List of strings
    expect(requestList.length, 2); // consent and location
    List<String> eventList = await getEventQueue(); // List of strings
    expect(eventList.length, 0);
  });
}
