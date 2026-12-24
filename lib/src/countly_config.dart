import 'configuration_interfaces/countly_config_apm.dart';
import 'configuration_interfaces/countly_config_content.dart';
import 'configuration_interfaces/countly_config_experimental.dart';
import 'configuration_interfaces/countly_config_limits.dart';
import 'configuration_interfaces/countly_config_push.dart';
import 'countly_flutter.dart';
import 'crash_data.dart';
import 'remote_config.dart';

class CountlyConfig {
  String _appKey;
  String _serverURL;
  String? _deviceID;

  String? _locationCity;
  String? _locationIpAddress;
  String? _locationCountryCode;
  bool? _loggingEnabled;
  LogListener? _logListener;
  bool _locationDisabled = false;
  bool _httpPostForced = true;
  Map<String, String>? _customNetworkRequestHeaders;
  String? _webSDKUrl;
  String? _locationGpsCoordinates;
  String? _daCampaignType;
  String? _daCampaignData;
  List<String>? _consents;
  int? _maxRequestQueueSize;
  bool? _manualSessionEnabled;
  bool? _shouldRequireConsent;
  String? _starRatingTextTitle;
  int? _eventQueueSizeThreshold;
  int? _sessionUpdateTimerDelay;
  String? _starRatingTextMessage;
  String? _starRatingTextDismiss;
  Map<String, String>? _location;
  String? _tamperingProtectionSalt;
  bool? _enableUnhandledCrashReporting;
  Map<String, String>? _iaAttributionValues;
  Map<String, dynamic>? _customCrashSegment;
  GlobalCrashFilterCallback? _globalCrashFilterCallback;
  Map<String, dynamic>? _providedUserProperties;
  bool _remoteConfigAutomaticTriggers = false;
  final List<RCDownloadCallback> _remoteConfigGlobalCallbacks = [];
  bool _remoteConfigValueCaching = false;
  Map<String, Object>? _globalViewSegmentation;
  bool _enableAllConsents = false;
  bool _autoEnrollABOnDownload = false;
  int? _requestDropAgeHours;
  String? _sdkBehaviorSettings;
  bool _backoffMechanismDisabled = false;
  bool _sdkBehaviorSettingsUpdatesDisabled = false;
  bool _requestCompressionEnabled = false;
  int? _requestTimeoutDuration;
  bool _storingDefaultPushConsentDisabled = false;
  bool _viewRestartForManualRecordingDisabled = false;
  bool _pushTokenSentAlways = false;
  bool _manualSessionControlHybridMode = false;
  Map<String, String>? _metricOverride;
  bool? _trackOrientationChanges;
  bool _clearStoredDeviceId = false;
  bool _sdkLoggingInProductionDisabled = false;
  bool _webViewDisabled = false;
  bool _healthCheckDisabled = false;
  List<String>? _appCrawlerNames;
  bool _recordAllThreadsWithCrash = false;
  bool _alertForNotificationsDisabled = false;

  /// instance of CountlyConfigApm
  final CountlyConfigApm _countlyConfigApmInstance = CountlyConfigApm();

  /// instance of CountlyConfigExperimental
  final CountlyConfigExperimental _countlyConfigExperimentalInstance = CountlyConfigExperimental();

  /// instance of CountlyConfigPush
  final CountlyConfigPush _countlyConfigPushInstance = CountlyConfigPush();

  /// instance of CountlyConfigLimits
  final CountlyConfigSDKInternalLimits _countlyConfigSDKInternalLimitsInstance = CountlyConfigSDKInternalLimits();

  /// instance of CountlyConfigContent
  final CountlyConfigContent _countlyConfigContentInstance = CountlyConfigContent();

  CountlyConfig(this._serverURL, this._appKey);

  /// Getters of private members
  String get appKey => _appKey;

  String? get deviceID => _deviceID;

  String get serverURL => _serverURL;

  String? get locationCity => _locationCity;

  String? get locationIpAddress => _locationIpAddress;

  String? get locationCountryCode => _locationCountryCode;

  List<String>? get consents => _consents;

  String? get locationGpsCoordinates => _locationGpsCoordinates;

  String? get daCampaignType => _daCampaignType;

  String? get daCampaignData => _daCampaignData;

  bool? get loggingEnabled => _loggingEnabled;

  LogListener? get logListener => _logListener;

  bool get locationDisabled => _locationDisabled;

  bool? get httpPostForced => _httpPostForced;

  Map<String, String>? get location => _location;

  Map<String, String>? get customNetworkRequestHeaders => _customNetworkRequestHeaders;


  int? get maxRequestQueueSize => _maxRequestQueueSize;

  bool? get manualSessionEnabled => _manualSessionEnabled;

  bool? get shouldRequireConsent => _shouldRequireConsent;

  String? get starRatingTextTitle => _starRatingTextTitle;

  String? get starRatingTextMessage => _starRatingTextMessage;

  String? get starRatingTextDismiss => _starRatingTextDismiss;

  int? get eventQueueSizeThreshold => _eventQueueSizeThreshold;

  int? get sessionUpdateTimerDelay => _sessionUpdateTimerDelay;

  String? get tamperingProtectionSalt => _tamperingProtectionSalt;

  String? get webSDKUrl => _webSDKUrl;

  Map<String, String>? get iaAttributionValues => _iaAttributionValues;

  Map<String, dynamic>? get customCrashSegment => _customCrashSegment;

  GlobalCrashFilterCallback? get globalCrashFilterCallback => _globalCrashFilterCallback;

  bool? get enableUnhandledCrashReporting => _enableUnhandledCrashReporting;

  Map<String, dynamic>? get providedUserProperties => _providedUserProperties;


  bool get remoteConfigAutomaticTriggers => _remoteConfigAutomaticTriggers;

  List<RCDownloadCallback> get remoteConfigGlobalCallbacks => _remoteConfigGlobalCallbacks;

  bool get remoteConfigValueCaching => _remoteConfigValueCaching;

  Map<String, Object>? get globalViewSegmentation => _globalViewSegmentation;

  bool get enableAllConsents => _enableAllConsents;

  bool get autoEnrollABOnDownload => _autoEnrollABOnDownload;

  int? get requestDropAgeHours => _requestDropAgeHours;

  String? get sdkBehaviorSettings => _sdkBehaviorSettings;

  bool get backoffMechanismDisabled => _backoffMechanismDisabled;

  bool get sdkBehaviorSettingsUpdatesDisabled => _sdkBehaviorSettingsUpdatesDisabled;

  bool get requestCompressionEnabled => _requestCompressionEnabled;

  int? get requestTimeoutDuration => _requestTimeoutDuration;

  bool get storingDefaultPushConsentDisabled => _storingDefaultPushConsentDisabled;

  bool get viewRestartForManualRecordingDisabled => _viewRestartForManualRecordingDisabled;

  bool get pushTokenSentAlways => _pushTokenSentAlways;

  bool get manualSessionControlHybridMode => _manualSessionControlHybridMode;

  Map<String, String>? get metricOverride => _metricOverride;

  bool? get trackOrientationChanges => _trackOrientationChanges;

  bool get clearStoredDeviceId => _clearStoredDeviceId;

  bool get sdkLoggingInProductionDisabled => _sdkLoggingInProductionDisabled;

  bool get webViewDisabled => _webViewDisabled;

  bool get healthCheckDisabled => _healthCheckDisabled;

  List<String>? get appCrawlerNames => _appCrawlerNames;

  bool get recordAllThreadsWithCrash => _recordAllThreadsWithCrash;

  bool get alertForNotificationsDisabled => _alertForNotificationsDisabled;

  /// getter for CountlyConfigApm instance that is used to access CountlyConfigApm methods
  CountlyConfigApm get apm => _countlyConfigApmInstance;

  /// getter for CountlyConfigExperimental instance that is used to access CountlyConfigExperimental methods
  CountlyConfigExperimental get experimental => _countlyConfigExperimentalInstance;

  /// getter for CountlyConfigLimits instance that is used to access CountlyConfigLimits methods
  CountlyConfigSDKInternalLimits get sdkInternalLimits => _countlyConfigSDKInternalLimitsInstance;

  /// getter for CountlyConfigContent instance that is used to access CountlyConfigContent methods
  CountlyConfigContent get content => _countlyConfigContentInstance;

  /// getter for CountlyConfigPush instance that is used to access CountlyConfigPush methods
  CountlyConfigPush get push => _countlyConfigPushInstance;

  /// URL of the Countly server to submit data to.
  /// Mandatory field.
  CountlyConfig setServerURL(String serverURL) {
    _serverURL = serverURL;
    return this;
  }

  /// app key for the application being tracked; find in the Countly Dashboard under Management &gt; Applications.
  /// Mandatory field.
  CountlyConfig setAppKey(String appKey) {
    _appKey = appKey;
    return this;
  }

  /// unique ID for the device the app is running on.
  CountlyConfig setDeviceId(String deviceID) {
    _deviceID = deviceID;
    return this;
  }

  /// enable temporary ID mode
  CountlyConfig enableTemporaryDeviceIDMode() {
    _deviceID = Countly.temporaryDeviceID;
    return this;
  }

  /// Set to true of you want to enable countly internal debugging logs
  /// those logs will be printed to the console
  CountlyConfig setLoggingEnabled(bool enabled) {
    _loggingEnabled = enabled;
    return this;
  }

  /// Sets a listener that receives every log message of the SDK and its level, also when logging is disabled.
  /// It receives the messages of the native SDK and of the Flutter layer, on web only those of the Flutter layer.
  /// The listener is called inside the SDK's own calls, so it should return quickly and must not call the SDK.
  CountlyConfig setLogListener(LogListener logListener) {
    _logListener = logListener;
    return this;
  }

  /// Call this to disable location tracking
  CountlyConfig disableLocation() {
    _locationDisabled = true;
    return this;
  }

  /// Set the optional salt to be used for calculating the checksum of requested data which will be sent with each request, using the &checksum field
  CountlyConfig setParameterTamperingProtectionSalt(String salt) {
    _tamperingProtectionSalt = salt;
    return this;
  }

  /// Set the threshold for event grouping. Event count that is below the
  /// threshold will be sent on update ticks.
  CountlyConfig setEventQueueSizeToSend(int threshold) {
    _eventQueueSizeThreshold = threshold;
    return this;
  }

  /// Sets the interval for the automatic session update calls
  /// min value 1 (1 second), smaller values are ignored
  /// max value 600 (10 minutes)
  /// [int delay] - delay in seconds
  CountlyConfig setUpdateSessionTimerDelay(int delay) {
    if (delay < 1) {
      Countly.log('setUpdateSessionTimerDelay, delay must be at least 1 second, ignoring [$delay]', logLevel: LogLevel.ERROR);
      return this;
    }
    _sessionUpdateTimerDelay = delay;
    return this;
  }

  /// Set custom crash segmentation which will be added to all recorded crashes
  /// [Map<String, dynamic> customCrashSegment] - crashSegment segmentation information. Accepted values are "Integer", "String", "Double", "Boolean"
  CountlyConfig setCustomCrashSegment(Map<String, dynamic> customCrashSegment) {
    _customCrashSegment = customCrashSegment;
    return this;
  }

  /// Sets a callback that is called with each crash recorded from Dart before it is sent: the Flutter and Dart errors
  /// recorded automatically, and those given to [Countly.logException], [Countly.logExceptionEx] and
  /// [Countly.logExceptionManual]. On web it is also called with the errors the Web SDK catches itself. Crashes the
  /// underlying Android and iOS SDKs catch themselves are not passed to it.
  ///
  /// Return true to drop the crash, or change the fields of the [CrashData] to change what is sent. When the callback
  /// throws, the crash is dropped, because the callback may be there to remove personal data.
  ///
  /// The callback is called inside the SDK's own calls, so it should return quickly and must not call the SDK. A crash
  /// recorded from it, also later by work it started, is sent without being filtered.
  ///
  /// Call [Countly.initWithConfig] at every start of the app, also when [Countly.isInitialized] returns true: on Android
  /// the native SDK can outlive the Flutter engine, and a new engine knows the callback only from its own config.
  CountlyConfig setGlobalCrashFilterCallback(GlobalCrashFilterCallback callback) {
    _globalCrashFilterCallback = callback;
    return this;
  }

  /// Set if consent should be required
  CountlyConfig setRequiresConsent(bool shouldRequireConsent) {
    _shouldRequireConsent = shouldRequireConsent;
    return this;
  }

  /// Sets which features are enabled in case consent is required
  CountlyConfig setConsentEnabled(List<String> consents) {
    _consents = consents;
    return this;
  }

  /// Set to 'false' if you want HTTP POST to be not used for all requests
  CountlyConfig setHttpPostForced(bool isForced) {
    _httpPostForced = isForced;
    return this;
  }

  /// Set if you want custom HTTP headers to be used for all requests
  CountlyConfig setCustomNetworkRequestHeaders(Map<String, String>? customNetworkRequestHeaders) {
    _customNetworkRequestHeaders = customNetworkRequestHeaders;
    return this;
  }

  /// Set the address the Countly Web SDK script is loaded from, for apps that host the script
  /// themselves, for example because content blockers block the default CDN address (web only).
  /// [String url]: full address of countly.min.js
  CountlyConfig setWebSDKUrl(String url) {
    if (url.isEmpty) {
      Countly.log('setWebSDKUrl, url cannot be empty, ignoring it', logLevel: LogLevel.ERROR);
      return this;
    }
    _webSDKUrl = url;
    return this;
  }

  /// the shown title text for the star rating dialogs.
  /// Currently implemented for Android only
  CountlyConfig setStarRatingTextTitle(String starRatingTextTitle) {
    _starRatingTextTitle = starRatingTextTitle;
    return this;
  }

  /// the shown message text for the star rating dialogs.
  CountlyConfig setStarRatingTextMessage(String starRatingTextMessage) {
    _starRatingTextMessage = starRatingTextMessage;
    return this;
  }

  /// the shown dismiss button text for the shown star rating dialogs.
  /// Currently implemented for Android only
  CountlyConfig setStarRatingTextDismiss(String starRatingTextDismiss) {
    _starRatingTextDismiss = starRatingTextDismiss;
    return this;
  }

  /// Call to enable uncaught crash reporting
  CountlyConfig enableCrashReporting() {
    _enableUnhandledCrashReporting = true;
    return this;
  }

  /// Set user location
  /// [String country_code] - ISO Country code for the user's country
  /// [String city] - Name of the user's city
  /// [String gpsCoordinates] - comma separate lat and lng values. For example, "56.42345,123.45325"
  /// [String ipAddress] - ip address
  CountlyConfig setLocation({String? countryCode, String? city, String? gpsCoordinates, String? ipAddress}) {
    _locationCountryCode = countryCode;
    _locationCity = city;
    _locationGpsCoordinates = gpsCoordinates;
    _locationIpAddress = ipAddress;
    return this;
  }

  /// This flag limits the number of requests that can be stored in the request queue when the Countly server is unavailable or unreachable.
  /// If the number of requests in the queue reaches the limit, the oldest requests in the queue will be dropped.
  /// [int maxSize] - Minimum value is "1".
  /// [int maxSize] - Default value is 1,000.
  CountlyConfig setMaxRequestQueueSize(int maxSize) {
    _maxRequestQueueSize = maxSize;
    return this;
  }

  /// Enable manual session handling
  CountlyConfig enableManualSessionHandling() {
    _manualSessionEnabled = true;
    return this;
  }

  /// Report direct user attribution
  CountlyConfig recordDirectAttribution(String campaignType, String campaignData) {
    _daCampaignType = campaignType;
    _daCampaignData = campaignData;
    return this;
  }

  /// Report indirect user attribution
  CountlyConfig recordIndirectAttribution(Map<String, String> attributionValues) {
    _iaAttributionValues = attributionValues;
    return this;
  }

  /// Used to provide user properties that would be sent as soon as possible
  CountlyConfig setUserProperties(Map<String, dynamic> userProperties) {
    _providedUserProperties = userProperties;
    return this;
  }

  /// Used to provide user properties that would be sent as soon as possible
  CountlyConfig enableRemoteConfigAutomaticTriggers() {
    _remoteConfigAutomaticTriggers = true;
    return this;
  }

  /// Used to register global callback for RC
  CountlyConfig remoteConfigRegisterGlobalCallback(RCDownloadCallback callback) {
    _remoteConfigGlobalCallbacks.add(callback);
    return this;
  }

  /// Used to disable RC Value caching
  CountlyConfig enableRemoteConfigValueCaching() {
    _remoteConfigValueCaching = true;
    return this;
  }

  /// Used to enable global view segmentation
  CountlyConfig setGlobalViewSegmentation(Map<String, Object> segmentation) {
    _globalViewSegmentation = segmentation;
    return this;
  }

  /// Used to give all consent at init time
  CountlyConfig giveAllConsents() {
    _enableAllConsents = true;
    return this;
  }

  /// This is used for enrolling user to AB testing on RC download
  CountlyConfig enrollABOnRCDownload() {
    _autoEnrollABOnDownload = true;
    return this;
  }

  /// This would set a time frame in which the requests older than the given hours would be dropped while sending a request
  /// Ex: Setting this to 10 would mean any requests created more than 10 hours ago would be dropped if they were in the queue
  /// [int dropAgeHours] A positive integer. Requests older than the 'dropAgeHours' (with respect to now) would be dropped
  CountlyConfig setRequestDropAgeHours(int dropAgeHours) {
    _requestDropAgeHours = dropAgeHours;
    return this;
  }

  /// Set the provided server config
  /// [String sdkBehaviorSettings] - provided server config
  /// This is used to provide the server config in case the server config is not available in the initializion time
  CountlyConfig setSDKBehaviorSettings(String sdkBehaviorSettings) {
    _sdkBehaviorSettings = sdkBehaviorSettings;
    return this;
  }

  /// Disable the backoff mechanism
  CountlyConfig disableBackoffMechanism() {
    _backoffMechanismDisabled = true;
    return this;
  }

  /// Disable the server config updates to the server
  CountlyConfig disableSDKBehaviorSettingsUpdates() {
    _sdkBehaviorSettingsUpdatesDisabled = true;
    return this;
  }

  /// Send request bodies between 1 KB and 1 MB gzip-compressed, once the server's SDK behavior settings answer
  /// says it reads them (Only for Android and iOS). It needs the SDK behavior settings updates, which
  /// [disableSDKBehaviorSettingsUpdates] turns off.
  CountlyConfig enableRequestCompression() {
    _requestCompressionEnabled = true;
    return this;
  }

  /// Set the request timeout duration in seconds
  /// [int requestTimeoutDuration] - duration in seconds
  CountlyConfig setRequestTimeoutDuration(int requestTimeoutDuration) {
    _requestTimeoutDuration = requestTimeoutDuration;
    return this;
  }

  /// Disable storing the default push consent on initialization
  CountlyConfig disableStoringDefaultPushConsent() {
    _storingDefaultPushConsentDisabled = true;
    return this;
  }

  /// Disable view restart for manual recording
  CountlyConfig disableViewRestartForManualRecording() {
    _viewRestartForManualRecordingDisabled = true;
    return this;
  }

  /// Send the push token to the server even when the user has not allowed notifications (iOS only).
  /// Such a token can receive silent notifications only, and it counts users who cannot see
  /// notifications as reachable, which skews push interaction stats.
  CountlyConfig sendPushTokenAlways() {
    _pushTokenSentAlways = true;
    return this;
  }

  /// Let the SDK update the running session automatically while manual session handling is enabled,
  /// so only "beginSession" and "endSession" have to be called. Works together with "enableManualSessionHandling"
  /// (Only for Android and iOS).
  CountlyConfig enableManualSessionControlHybridMode() {
    _manualSessionControlHybridMode = true;
    return this;
  }

  /// Override the metrics sent when a session begins, or add custom ones (Only for Android and iOS).
  /// An overridden "_app_version" applies to every request in Android, and only to the session metrics in iOS.
  /// [Map<String, String> metrics]: metric names and their values, for example {"_carrier": "Custom carrier"}
  CountlyConfig setMetricOverride(Map<String, String> metrics) {
    if (metrics.isEmpty) {
      Countly.log('setMetricOverride, no metrics were provided, ignoring the call', logLevel: LogLevel.WARNING);
      return this;
    }
    _metricOverride = metrics;
    return this;
  }

  /// Set if the SDK records the device orientation and its changes. It does by default (Only for Android and iOS).
  CountlyConfig setTrackOrientationChanges(bool shouldTrack) {
    _trackOrientationChanges = shouldTrack;
    return this;
  }

  /// Clear the stored device ID when the SDK starts, so the device ID given with "setDeviceId" is used. Without one,
  /// Android generates a new ID on every start while iOS keeps its generated ID. Meant for development only
  /// (Only for Android and iOS).
  CountlyConfig enableClearStoredDeviceId() {
    _clearStoredDeviceId = true;
    return this;
  }

  /// Keep the SDK logs off in release builds, even when logging is enabled (Only for Android).
  CountlyConfig disableSDKLoggingInProduction() {
    _sdkLoggingInProductionDisabled = true;
    return this;
  }

  /// Turn off every feature shown in a web view: content, feedback widgets and the rating popup (Only for Android).
  CountlyConfig disableWebView() {
    _webViewDisabled = true;
    return this;
  }

  /// Stop the health check request the SDK sends once per initialization (Only for Android and iOS).
  CountlyConfig disableHealthCheck() {
    _healthCheckDisabled = true;
    return this;
  }

  /// Add device names to the app crawlers whose data the SDK ignores, next to the built-in "Calypso AppCrawler"
  /// (Only for Android).
  /// [List<String> names]: the device names
  CountlyConfig setAppCrawlerNames(List<String> names) {
    _appCrawlerNames = names;
    return this;
  }

  /// Add the stack traces of all Java threads to the crashes recorded in Android, errors reported from Dart included
  /// (Only for Android).
  CountlyConfig enableRecordAllThreadsWithCrash() {
    _recordAllThreadsWithCrash = true;
    return this;
  }

  /// Do not show the Countly push notifications that arrive while the app is in the foreground (Only for iOS).
  CountlyConfig doNotShowAlertForNotifications() {
    _alertForNotificationsDisabled = true;
    return this;
  }
}
