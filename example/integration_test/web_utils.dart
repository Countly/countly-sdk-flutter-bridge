import 'dart:js_interop';

/// Clears localStorage on web platforms.
@JS('localStorage.clear')
external void clearWebLocalStorage();
