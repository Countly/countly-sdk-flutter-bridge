import 'package:countly_flutter/countly_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../utils.dart';

void main() {
  patrolTest('BM_201C_backoffDelay_oldRequests', (PatrolIntegrationTester $) async {
    List<Map<String, List<String>>> requestArray = <Map<String, List<String>>>[];

    // Initialize the SDK
    CountlyConfig config = CountlyConfig(TEST_SERVER_URL, APP_KEY).enableManualSessionHandling().setLoggingEnabled(true);
    await Countly.initWithConfig(config);

    storeRequest({
      "azd": "begin_session",
      "timestamp": "1747083600000",
      "app_key": APP_KEY,
      "device_id": "1234567890",
    });

    storeRequest({
      "yuz": "ttf",
      "timestamp": "1747083600000",
      "app_key": APP_KEY,
      "device_id": "1234567890",
    });

    storeRequest({
      "hgj": "sss",
      "timestamp": "1747083600000",
      "app_key": APP_KEY,
      "device_id": "1234567890",
    });

    storeRequest({
      "ffg": "aaa",
      "timestamp": "1747083600000",
      "app_key": APP_KEY,
      "device_id": "1234567890",
    });

    Countly.instance.sessions.beginSession();

    // Get request and event queues from native side
    List<String> requestList = await getRequestQueue(); // List of strings
    List<String> eventList = await getEventQueue(); // List of json objects

    expect(requestList.length, 5);
    expect(eventList.length, 1);

    await createServer(requestArray, delay: 11);
    Countly.instance.attemptToSendStoredRequests();

    // each answer takes 11s, and a send that failed before the server existed can hold the iOS queue for its 30s timeout
    await waitUntil(() async => (await getRequestQueue()).length <= 1, timeout: const Duration(seconds: 180), interval: const Duration(seconds: 1));
    // longer than one 11s answer, so a request sent after the backoff would show
    await Future.delayed(const Duration(seconds: 15));
    requestList = await getRequestQueue();
    eventList = await getEventQueue();
    expect(requestList.length, 1); // backed off after session req
    expect(eventList.length, 0);
  });
}
