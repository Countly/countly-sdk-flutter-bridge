package ly.count.android.sdk.messaging;

/**
 * Tells the plugin whether Countly Push is set up, which the Android SDK has no public call for. It is in the package
 * of the SDK because it reads a package-private field.
 */
public final class CountlyPushState {
    private CountlyPushState() {
    }

    /**
     * Whether Countly Push is set up in this process, by the plugin or by the native code of the app.
     *
     * @return true when "CountlyPush.init" has finished
     */
    public static boolean isInitialized() {
        return CountlyPush.initFinished;
    }
}
