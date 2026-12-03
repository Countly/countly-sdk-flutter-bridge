import 'package:countly_flutter/countly_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../utils.dart';

void main() {
  patrolTest('BM_000_base', (PatrolIntegrationTester $) async {
    List<Map<String, List<String>>> requestArray = <Map<String, List<String>>>[];
    // Initialize the SDK
    CountlyConfig config = CountlyConfig(TEST_SERVER_URL, APP_KEY).enableManualSessionHandling().setLoggingEnabled(true);
    await Countly.initWithConfig(config);

    Countly.instance.sessions.beginSession();
    Countly.instance.events.recordEvent("test_event");

    // Get request and event queues from native side
    List<String> requestList = await getRequestQueue(); // List of strings
    List<String> eventList = await getEventQueue(); // List of json objects
    // check the queues are not empty
    printQueues(requestList, eventList);
    expect(requestList.isNotEmpty, true);
    expect(eventList.isNotEmpty, true);

    // start the server only now, so the requests stay in the queue for the checks above
    await createServer(requestArray);
    // a send that failed before the server existed can hold the iOS queue until its 30s request timeout
    await waitUntil(() async {
      await Countly.instance.attemptToSendStoredRequests();
      return (await getRequestQueue()).isEmpty && (await getEventQueue()).isEmpty;
    }, timeout: const Duration(seconds: 45), interval: const Duration(seconds: 2));

    // check queues are empty
    requestList = await getRequestQueue();
    eventList = await getEventQueue();
    printQueues(requestList, eventList);
    expect(requestList.isEmpty, true);
    expect(eventList.isEmpty, true);
  });
}
