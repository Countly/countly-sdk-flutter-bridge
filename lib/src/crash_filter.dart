import 'dart:async';

import 'countly_flutter.dart';
import 'crash_data.dart';

/// Runs the crash filter the app set with `CountlyConfig.setGlobalCrashFilterCallback`.
class CrashFilter {
  /// The filter of the app, or null when it set none.
  static GlobalCrashFilterCallback? callback;

  /// Marks the zone the filter runs in, so that a crash recorded from it does not call the filter again.
  static final Object _zoneKey = Object();

  /// Passes a crash to the filter and returns the crash to send, or null when the filter drops it. A filter that
  /// throws drops the crash too, because it may be there to remove personal data. An error in work the filter
  /// started is only logged, as recording it would start the filter, and the same work, again.
  static CrashData? apply(String stackTrace, Map<String, Object>? segmentation, bool fatal) {
    final GlobalCrashFilterCallback? filter = callback;
    if (filter == null || Zone.current[_zoneKey] != null) {
      return CrashData(stackTrace, segmentation ?? <String, Object>{}, fatal);
    }
    // A copy, lists included, so that the filter cannot change what belongs to the app.
    final Map<String, Object> copy = <String, Object>{};
    segmentation?.forEach((String key, Object value) => copy[key] = value is List ? value.toList() : value);

    final CrashData crash = CrashData(stackTrace, copy, fatal);
    bool drop = true;
    runZonedGuarded(() {
      drop = filter(crash);
    }, (Object error, StackTrace stack) {
      Countly.log('CrashFilter, the crash filter threw an error: $error', logLevel: LogLevel.ERROR);
    }, zoneValues: <Object, Object>{_zoneKey: true});
    return drop ? null : crash;
  }
}
