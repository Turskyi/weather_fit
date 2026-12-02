import 'dart:async';
import 'dart:typed_data';

import 'package:feedback/feedback.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_fit/entities/enums/feedback_submission_type.dart';
import 'package:weather_fit/extensions/build_context_extensions.dart';
import 'package:weather_fit/res/constants/constants.dart' as constants;
import 'package:weather_fit/router/app_route.dart';
import 'package:weather_fit/router/navigator.dart';
import 'package:weather_fit/settings/bloc/settings_bloc.dart';

class SettingsStateListenerContent extends StatefulWidget {
  const SettingsStateListenerContent({this.child, super.key});

  final Widget? child;

  @override
  State<SettingsStateListenerContent> createState() {
    return _SettingsStateListenerContentState();
  }
}

class _SettingsStateListenerContentState
    extends State<SettingsStateListenerContent> {
  FeedbackController? _feedbackController;
  bool _isFeedbackControllerInitialized = false;
  bool _isDisposing = false;
  OverlayEntry? _temporaryMessageOverlayEntry;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listener: _settingsBlocStateListener,
      child: widget.child,
    );
  }

  @override
  void dispose() {
    _isDisposing = true;
    // Immediately remove the listener.
    _feedbackController?.removeListener(_onFeedbackChanged);

    // Dispose the controller right away.
    _feedbackController?.dispose();
    _feedbackController = null;
    _isFeedbackControllerInitialized = false;

    // Ensure the overlay entry is removed if the widget is disposed,
    // especially if the `Future.delayed` hasn't completed.
    _removeTemporaryMessageOverlay();
    super.dispose();
  }

  void _settingsBlocStateListener(BuildContext context, SettingsState state) {
    if (state is FeedbackState) {
      if (context.isExtraSmallScreen) {
        _sendFeedbackImmediately(
          errorText: state.errorMessage,
          query: state.query,
        );
      } else {
        _showFeedbackUi();
      }
    } else if (state is LoadingSettingsState) {
      _showFeedbackSendingLoadingDialog();
    } else if (state is FeedbackSent) {
      _notifyFeedbackSent();

      Future<void>.delayed(const Duration(seconds: 1), () {
        // CRITICAL: Use the `navigatorKey`'s context for dialogs/navigation.
        final BuildContext? dialogContext = navigatorKey.currentContext;
        if (dialogContext != null &&
            dialogContext.mounted &&
            Navigator.of(dialogContext).canPop()) {
          Navigator.of(dialogContext).popAndPushNamed(AppRoute.weather.path);
        }
      });
    } else if (state is SettingsError) {
      _showTemporaryMessage(state.errorMessage);
    }
  }

  Future<void> _sendFeedbackImmediately({
    required String errorText,
    String query = '',
  }) async {
    try {
      final Uint8List screenshot = await _captureWidgetScreenshot();

      final String feedbackText =
          'Smart Watch user report\n'
          'Device: Smart Watch (detected extra small)\n'
          'Error: $errorText\n'
          'Query: ${query.isEmpty ? '(empty)' : query}\n'
          'Timestamp: ${DateTime.now().toIso8601String()}';

      if (mounted) {
        final Size size = MediaQuery.sizeOf(context);
        final UserFeedback feedback = UserFeedback(
          text: feedbackText,
          screenshot: screenshot,
          extra: <String, Object?>{
            constants.kScreenSizeProperty: '${size.width}x${size.height}',
          },
        );

        context.read<SettingsBloc>().add(
          SubmitFeedbackEvent(
            feedback: feedback,
            submissionType: FeedbackSubmissionType.automatic,
          ),
        );
      }
    } catch (e, stack) {
      debugPrint(
        'Error sending automatic feedback in SettingsPage: $e\n$stack',
      );
      _showTemporaryMessage(translate('feedback.failed_short'));
      if (mounted) {
        // CRITICAL: Use the navigatorKey's context for dialogs/navigation.
        final BuildContext? dialogContext = navigatorKey.currentContext;
        if (dialogContext != null &&
            dialogContext.mounted &&
            Navigator.of(dialogContext).canPop()) {
          Navigator.of(dialogContext, rootNavigator: true).pop();
        }
      }
    }
  }

  void _showFeedbackSendingLoadingDialog() {
    // CRITICAL: Use the `navigatorKey`'s context for dialogs/navigation
    final BuildContext? dialogContext = navigatorKey.currentContext;

    if (dialogContext != null) {
      showDialog<void>(
        context: dialogContext,
        barrierDismissible: false,
        builder: (BuildContext context) {
          final ThemeData theme = Theme.of(context);
          final TextTheme textTheme = theme.textTheme;
          final double loadingSize = 32.0;
          return Dialog(
            backgroundColor: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: <Widget>[
                  SizedBox(
                    height: loadingSize,
                    width: loadingSize,
                    child: const CircularProgressIndicator(strokeWidth: 3),
                  ),
                  Text(
                    translate('feedback.sending_short'),
                    textAlign: TextAlign.center,
                    style: context.isExtraSmallScreen
                        ? textTheme.bodySmall
                        : textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      debugPrint(
        'WARNING: navigatorKey.currentContext is null. '
        'Falling back to a temporary sending message.',
      );
      _showTemporaryMessage(translate('feedback.sending_short'));
    }
  }

  /// Returns an empty [Uint8List] as a screenshot placeholder for the
  /// automatic feedback path (extra-small / smart-watch screens).
  ///
  /// **Why an empty array is the correct return value:**
  ///
  /// This method is only called from [_sendFeedbackImmediately], which submits
  /// feedback via Resend. Resend does not support file attachments, so a real
  /// screenshot could never be included in the outgoing email regardless of
  /// what this method returns.
  ///
  /// For reference, the manual [BetterFeedback] flow on Android and iOS *does*
  /// attach a screenshot — `BetterFeedback` captures it internally and
  /// `FlutterEmailSender` writes the bytes to a temp file and attaches it.
  /// On Web and macOS the manual path also discards screenshots because
  /// `mailto:` URIs cannot carry attachments.
  ///
  /// Additionally, the Flutter rendering limitation described in
  /// https://github.com/flutter/flutter/issues/22308 would make reliable
  /// off-screen capture difficult on some platforms, but the Resend constraint
  /// alone makes implementing actual capture unnecessary.
  Future<Uint8List> _captureWidgetScreenshot() {
    return Future<Uint8List>.value(Uint8List(0));
  }

  void _notifyFeedbackSent() {
    _feedbackController?.hide();
    // Let user know that his feedback is sent.
    _showTemporaryMessage(translate('feedback.sent'));
  }

  void _showFeedbackUi() {
    if (_isDisposing) return;
    if (!_isFeedbackControllerInitialized) {
      _feedbackController = BetterFeedback.of(context);
      _isFeedbackControllerInitialized = true;
    }
    if (_feedbackController != null) {
      _feedbackController?.show(
        (UserFeedback feedback) => context.read<SettingsBloc>().add(
          SubmitFeedbackEvent(feedback: feedback),
        ),
      );
      _feedbackController?.addListener(_onFeedbackChanged);
    }
  }

  void _onFeedbackChanged() {
    if (_isDisposing) return;
    final bool? isVisible = _feedbackController?.isVisible;
    if (isVisible == false) {
      _feedbackController?.removeListener(_onFeedbackChanged);
      _feedbackController = null;
      _isFeedbackControllerInitialized = false;
      context.read<SettingsBloc>().add(const ClosingFeedbackEvent());
    }
  }

  void _showTemporaryMessage(String message) {
    // Ensure we have access to an `OverlayState`.
    final OverlayState? overlayState = navigatorKey.currentState?.overlay;

    if (overlayState != null) {
      // Remove any existing temporary message overlay to prevent stacking.
      _removeTemporaryMessageOverlay();

      _temporaryMessageOverlayEntry = OverlayEntry(
        builder: (BuildContext overlayContext) {
          final ThemeData theme = Theme.of(overlayContext);
          final ColorScheme colorScheme = theme.colorScheme;
          final TextTheme textTheme = theme.textTheme;

          // It's good practice to use a `Material` widget as the root of the
          // overlay entry.
          return Material(
            color: Colors.transparent,
            // Makes the Material widget itself transparent.
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.only(
                  bottom: 50.0,
                  left: 24.0,
                  right: 24.0,
                ),
                // Adjust margin as needed
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 14.0,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.inverseSurface.withValues(alpha: 0.9),
                  // Similar to SnackBar background.
                  borderRadius: BorderRadius.circular(8.0),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.26),
                      blurRadius: 10.0,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onInverseSurface,
                  ),
                ),
              ),
            ),
          );
        },
      );

      overlayState.insert(_temporaryMessageOverlayEntry!);

      // Use `Future.delayed` for self-dismissal.
      Future<void>.delayed(const Duration(seconds: 2), () {
        _removeTemporaryMessageOverlay();
      });
    } else {
      // If `overlayState` is truly null, this is a critical issue with app
      // setup.
      // We can't show the overlay-based message.
      // Logging an error is appropriate here.
      debugPrint(
        'CRITICAL: OverlayState not found. Cannot display temporary message.',
      );
    }
  }

  void _removeTemporaryMessageOverlay() {
    // Check if the entry is still part of an overlay and `mounted`.
    // While `_temporaryMessageOverlayEntry?.remove()` is generally safe,
    // being explicit can prevent errors if `remove()` was called rapidly
    // or if the state changes unexpectedly.
    if (_temporaryMessageOverlayEntry?.mounted == true) {
      _temporaryMessageOverlayEntry?.remove();
    }
    _temporaryMessageOverlayEntry = null;
  }
}
