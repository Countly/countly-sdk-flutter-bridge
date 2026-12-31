typedef OnClosedCallback = void Function();
typedef OnFinishedCallback = void Function(String error);

/// Callbacks of a widget presented with "presentNPS", "presentSurvey" or "presentRating". They are
/// not called on web.
class FeedbackCallback {
  /// Called when the widget is closed.
  final OnClosedCallback onClosed;

  /// Called with an error before init, and in Android when showing the chosen widget fails. It is not
  /// called when no widget can be found to present. In iOS, and for some widgets in Android, it is
  /// also called with an empty string once the widget is shown.
  final OnFinishedCallback onFinished;

  FeedbackCallback({required this.onClosed, required this.onFinished});
}

abstract class Feedback {
  /// Present an NPS widget. The feedback consent is needed.
  /// [String? nameIDorTag] - name, ID or tag of the widget, the first NPS widget if null or empty.
  /// When none matches, Android presents nothing, iOS and web present the first NPS widget
  /// [FeedbackCallback? feedbackCallback] - callbacks of the presented widget, not called on web
  Future<void> presentNPS([String? nameIDorTag, FeedbackCallback? feedbackCallback]);

  /// Present a rating widget. The feedback consent is needed.
  /// [String? nameIDorTag] - name, ID or tag of the widget, the first rating widget if null or empty.
  /// When none matches, Android presents nothing, iOS and web present the first rating widget
  /// [FeedbackCallback? feedbackCallback] - callbacks of the presented widget, not called on web
  Future<void> presentRating([String? nameIDorTag, FeedbackCallback? feedbackCallback]);

  /// Present a survey widget. The feedback consent is needed.
  /// [String? nameIDorTag] - name, ID or tag of the widget, the first survey widget if null or empty.
  /// When none matches, Android presents nothing, iOS and web present the first survey widget
  /// [FeedbackCallback? feedbackCallback] - callbacks of the presented widget, not called on web
  Future<void> presentSurvey([String? nameIDorTag, FeedbackCallback? feedbackCallback]);
}
