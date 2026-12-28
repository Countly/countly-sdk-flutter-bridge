import 'dart:io';

import 'package:countly_flutter/countly_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../utils.dart';

/// The token requests in the request queue, oldest first, as their parameters. In Android those with a
/// token Firebase itself gave the example app are left out.
Future<List<Map<String, String>>> tokenRequests() async {
  final List<String> queue = await getRequestQueue();
  return queue.map(Uri.splitQueryString).where((Map<String, String> request) {
    final String? androidToken = request['android_token'];
    return request['token_session'] == '1' && (androidToken == null || androidToken.isEmpty || androidToken.startsWith('fake-'));
  }).toList();
}

/// The push token calls make the token requests of the native SDK, without a call to
/// askForNotificationPermission before them. In iOS the SDK gets the token itself, so there only the
/// call that clears it makes a request on a simulator. In Android the token cannot be cleared.
void main() {
  patrolTest('The push token calls make token requests', (PatrolIntegrationTester $) async {
    await Countly.initWithConfig(CountlyConfig(SERVER_URL, APP_KEY).setLoggingEnabled(true));

    if (Platform.isIOS) {
      // A simulator that gets no token makes the SDK clear it at start, so the requests are counted from here.
      await Future<void>.delayed(const Duration(seconds: 3));
      final int before = (await tokenRequests()).length;
      expect(await Countly.onTokenRefresh('fake-flutter-token'), 'onTokenRefresh is not available in iOS');
      expect(await Countly.clearPushNotificationToken(), 'clearPushNotificationToken: success');
      expect(await waitUntil(() async => (await tokenRequests()).length > before), isTrue);

      final List<Map<String, String>> requests = await tokenRequests();
      print('token requests: $requests');
      expect(requests.where((Map<String, String> request) => request['ios_token'] == 'fake-flutter-token'), isEmpty);
      expect(requests.last['ios_token'], '');
      expect(requests.last['test_mode'], '0');
      return;
    }

    expect(await tokenRequests(), isEmpty);
    expect(await Countly.onTokenRefresh('fake-flutter-token'), 'onTokenRefresh: success');
    // The same token goes out again within 60 seconds only for another device ID.
    await Countly.instance.deviceId.changeWithMerge('push-token-merged-id');
    expect(await Countly.recordPushNotificationToken(), 'recordPushNotificationToken: success');
    expect(await Countly.clearPushNotificationToken(), 'clearPushNotificationToken is not available in Android');
    expect(await Countly.onTokenRefresh('fake-flutter-token/2', MessagingProvider.HMS), 'onTokenRefresh: success');

    // The Android SDK queues a token request 10 seconds after it gets the token.
    await waitUntil(() async => (await tokenRequests()).length >= 3);
    final List<Map<String, String>> requests = await tokenRequests();
    print('token requests: $requests');
    expect(requests.map((Map<String, String> request) => [request['android_token'], request['token_provider']]).toList(), [
      ['fake-flutter-token', 'FCM'],
      ['fake-flutter-token', 'FCM'],
      ['fake-flutter-token/2', 'HMS'],
    ]);
  }, skip: Countly.BUILDING_WITH_PUSH_DISABLED); // the no-push flavour has no push notifications
}
