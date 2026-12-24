/// Called with each crash recorded from Dart before it is sent. Return true to drop the crash. The fields of [crash]
/// can be changed to change what is sent.
typedef GlobalCrashFilterCallback = bool Function(CrashData crash);

/// A crash recorded from Dart, as the crash filter set with `CountlyConfig.setGlobalCrashFilterCallback` sees it.
class CrashData {
  /// Creates the crash data the crash filter receives.
  CrashData(this.stackTrace, this.crashSegmentation, this.fatal);

  /// The error and its stack trace.
  String stackTrace;

  /// The segmentation given when the crash was recorded, without the custom crash segmentation set in the config.
  Map<String, Object> crashSegmentation;

  /// Whether the crash is fatal.
  bool fatal;
}
