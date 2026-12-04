part of '../internet_connection_checker_plus.dart';

/// A callback function for checking if a specific internet endpoint is
/// reachable.
///
/// Takes a single [InternetCheckOption] and returns a
/// [Future] that completes with an [InternetCheckResult].
///
/// This allows for complete customization of how connectivity is checked for
/// each endpoint.
typedef ConnectivityCheckCallback = Future<InternetCheckResult> Function(
  InternetCheckOption option,
);

/// A utility class for checking internet connectivity status.
///
/// This class provides functionality to monitor and verify internet
/// connectivity by checking reachability to various [Uri]s. It relies on the
/// [http][http_link] package for making network requests.
///
/// [http_link]: https://pub.dev/packages/http
///
/// <br />
///
/// ## Usage
///
/// <hr />
///
/// ### Checking for internet connectivity
///
/// ```dart
/// import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
///
/// bool result = await InternetConnection().hasInternetAccess;
/// ```
///
/// <br />
///
/// ### Listening for internet connectivity changes
///
/// ```dart
/// import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
///
/// final listener = InternetConnection().onStatusChange.listen(
///   (InternetStatus status) {
///     switch (status) {
///       case InternetStatus.connected:
///         // The internet is now connected
///         break;
///       case InternetStatus.disconnected:
///         // The internet is now disconnected
///         break;
///     }
///   },
/// );
/// ```
///
/// Don't forget to cancel the subscription when it is no longer needed. This
/// will prevent memory leaks and free up resources.
///
/// ```dart
/// listener.cancel();
/// ```
class InternetConnection {
  /// Returns the singleton instance of [InternetConnection].
  factory InternetConnection() => _instance;

  /// Creates an instance of [InternetConnection].
  ///
  /// The [checkInterval] defines the interval duration between status checks.
  ///
  /// The [customCheckOptions] specify the list of [Uri]s to check for
  /// connectivity.
  ///
  /// The [useDefaultOptions] flag indicates whether to use the default [Uri]s.
  /// - If [useDefaultOptions] is `true` (default), the default [Uri]s will be
  /// used along with any [customCheckOptions] provided.
  ///
  /// - If [useDefaultOptions] is `false`, you must provide a non-empty
  /// [customCheckOptions] list.
  ///
  /// The [customConnectivityCheck] allows you to provide a custom method for
  /// checking endpoint reachability. If provided, it will be used for all
  /// connectivity checks instead of the default HTTP HEAD request
  /// implementation.
  ///
  /// The [backoffOptions] enables exponential backoff for the polling
  /// interval used by [onStatusChange]. Defaults to `null`, which preserves
  /// the existing fixed-[checkInterval] polling behaviour exactly. When
  /// provided, the delay grows on consecutive failures (as configured by
  /// [ExponentialBackoffOptions]), resets to [checkInterval] as soon as the
  /// connection is restored, and resets to the configured initial delay
  /// whenever [setIntervalAndResetTimer] is called or the last listener
  /// cancels.
  ///
  /// Make sure to call [dispose] when this instance is no longer needed to free
  /// up resources.
  InternetConnection.createInstance({
    Duration? checkInterval,
    List<InternetCheckOption>? customCheckOptions,
    bool useDefaultOptions = true,
    this.enableStrictCheck = false,
    this.customConnectivityCheck,
    this.triggerStream,
    this.backoffOptions,
  })  : _checkInterval = checkInterval ?? _defaultCheckInterval,
        _currentBackoffDelay = backoffOptions?.resolveInitialDelay(
              checkInterval ?? _defaultCheckInterval,
            ) ??
            Duration.zero,
        assert(
          useDefaultOptions || customCheckOptions?.isNotEmpty == true,
          'You must provide a list of options if you are not using the '
          'default ones.',
        ) {
    _internetCheckOptions = List.unmodifiable([
      if (useDefaultOptions) ..._defaultCheckOptions,
      if (customCheckOptions != null) ...customCheckOptions,
    ]);

    _statusController.onListen = () {
      _startListeningToTriggerEvents();
      _maybeEmitStatusUpdate();
    };
    _statusController.onCancel = _handleStatusChangeCancel;
  }

  /// The default check interval duration.
  static const _defaultCheckInterval = Duration(seconds: 10);

  /// The default list of [Uri]s used for checking internet reachability.
  static final _defaultCheckOptions = List<InternetCheckOption>.unmodifiable([
    InternetCheckOption(uri: Uri.parse('https://one.one.one.one')),
    InternetCheckOption(uri: Uri.parse('https://icanhazip.com')),
    InternetCheckOption(
      uri: Uri.parse(
        'https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js',
      ),
    ),
    InternetCheckOption(
      uri: Uri.parse('https://captive.apple.com/internet-check'),
    ),
  ]);

  /// The list of [Uri]s used for checking internet reachability.
  late final List<InternetCheckOption> _internetCheckOptions;

  /// The controller for the internet connection status stream.
  final _statusController = StreamController<InternetStatus>.broadcast();

  /// The singleton instance of [InternetConnection].
  static final _instance = InternetConnection.createInstance();

  /// The HTTP client used for making network requests.
  /// Reusing this client might prevent unnecessary TCP/TLS handshakes on every
  /// check.
  late final _httpClient = http.Client();

  /// The duration between consecutive status checks.
  ///
  /// Defaults to [_defaultCheckInterval].
  Duration _checkInterval;

  /// If `true`, all checks must be successful to consider the internet as
  /// connected.
  ///
  /// If `false`, only one successful check is required to consider the internet
  /// as connected.
  ///
  /// Defaults to `false`.
  ///
  /// **Important:** Use this feature only with custom-defined Uris, not with
  /// the default ones, to avoid potential issues with reliability or service
  /// outages.
  final bool enableStrictCheck;

  /// Function to check reachability of a single network endpoint.
  ///
  /// This can be customized to allow for different ways of checking
  /// connectivity.
  final ConnectivityCheckCallback? customConnectivityCheck;

  /// An optional stream that triggers an immediate internet connection check
  /// whenever it emits an event.
  final Stream? triggerStream;

  /// The exponential backoff configuration for the polling interval used by
  /// [onStatusChange].
  ///
  /// When `null` (the default), the polling interval stays fixed at
  /// [checkInterval]. When provided, the delay grows on consecutive failures
  /// and resets to [checkInterval] when the connection is restored.
  final ExponentialBackoffOptions? backoffOptions;

  /// Whether the backoff state was forcefully reset by an interval change.
  bool _backoffNeedsReset = false;

  /// The live backoff delay, updated each polling cycle when [backoffOptions]
  /// is set.
  ///
  /// Resets to the configured initial delay on reconnect or subscription
  /// cancel.
  Duration _currentBackoffDelay;

  /// The last known internet connection status result.
  InternetStatus? _lastStatus;

  /// The handle for the timer used for periodic status checks.
  Timer? _timerHandle;

  /// A counter that goes up by 1 every time something reschedules the
  /// polling timer directly, i.e. [setIntervalAndResetTimer] or a listener
  /// cancelling (see [_handleStatusChangeCancel]).
  ///
  /// [_maybeEmitStatusUpdate] reads this value before it starts checking the
  /// connection, then compares it again after the check finishes. If the
  /// numbers don't match, someone else already changed the backoff state and
  /// scheduled its own timer while the check was still running, so this (now
  /// outdated) run must not touch [_currentBackoffDelay]/[_backoffNeedsReset]
  /// or schedule another timer on top of it.
  int _timerVersion = 0;

  /// A counter that goes up by 1 every time a listener cancels its
  /// subscription (see [_handleStatusChangeCancel]).
  ///
  /// [_maybeEmitStatusUpdate] reads this value before it starts checking the
  /// connection, then compares it again after the check finishes. If the
  /// numbers don't match, a cancel (and possibly a resubscribe) happened
  /// while the check was still running, so that check's result is thrown
  /// away instead of being sent to whoever is listening now.
  int _subscriptionVersion = 0;

  /// Checks if the [Uri] specified in [option] is reachable.
  ///
  /// Returns a [Future] that completes with an [InternetCheckResult] indicating
  /// whether the host is reachable or not.
  Future<InternetCheckResult> _checkReachabilityFor(
    InternetCheckOption option,
  ) async {
    try {
      if (customConnectivityCheck != null) {
        return await customConnectivityCheck!.call(option);
      }

      final response = await _httpClient
          .head(option.uri, headers: option.headers)
          .timeout(option.timeout);

      return InternetCheckResult(
        option: option,
        isSuccess: option.responseStatusFn(response),
      );
    } catch (_) {
      return InternetCheckResult(
        option: option,
        isSuccess: false,
      );
    }
  }

  /// Updates the interval between connection checks to the given [duration] and
  /// resets the connection checking timer.
  void setIntervalAndResetTimer(Duration duration) {
    _checkInterval = duration;
    if (backoffOptions != null) {
      _currentBackoffDelay = backoffOptions!.resolveInitialDelay(duration);
      _backoffNeedsReset = true;
    }
    _timerVersion++;
    _timerHandle?.cancel();
    _timerHandle = Timer(_checkInterval, _maybeEmitStatusUpdate);
  }

  /// Returns the current duration between connection checks.
  Duration get checkInterval => _checkInterval;

  /// Returns the delay that will be used before the next poll when
  /// [backoffOptions] is set.
  ///
  /// Exposed so apps can surface "retrying in Xs" style UI. Resets to the
  /// configured initial delay on reconnect, on [setIntervalAndResetTimer],
  /// and when the last listener cancels.
  Duration get currentBackoffDelay => _currentBackoffDelay;

  /// Checks if there is internet access by verifying connectivity to the
  /// specified [Uri]s.
  ///
  /// Returns a [Future] that completes with a boolean value indicating
  /// whether internet access is available or not.
  Future<bool> get hasInternetAccess async {
    final completer = Completer<bool>();
    int remainingChecks = _internetCheckOptions.length;
    int successCount = 0;

    for (final option in _internetCheckOptions) {
      unawaited(
        _checkReachabilityFor(option).then((result) {
          if (result.isSuccess) {
            successCount += 1;
          }

          remainingChecks -= 1;

          if (completer.isCompleted) return;

          if (!enableStrictCheck && result.isSuccess) {
            // Return true immediately if not in strict mode and a success is found.
            completer.complete(true);
          } else if (enableStrictCheck && remainingChecks == 0) {
            // In strict mode, complete only when all checks are done.
            completer.complete(successCount == _internetCheckOptions.length);
          } else if (!enableStrictCheck && remainingChecks == 0) {
            // In non-strict mode, complete as false if no success is found.
            completer.complete(false);
          }
        }),
      );
    }

    return completer.future;
  }

  /// Returns the current internet connection status.
  ///
  /// Returns a [Future] that completes with the [InternetStatus] indicating
  /// the current internet connection status.
  Future<InternetStatus> get internetStatus async => await hasInternetAccess
      ? InternetStatus.connected
      : InternetStatus.disconnected;

  /// Internal method for emitting status updates.
  ///
  /// Updates the status and emits it if there are listeners.
  Future<void> _maybeEmitStatusUpdate() async {
    _timerHandle?.cancel();
    _timerHandle = null;

    if (!_statusController.hasListener) return;

    final timerVersion = _timerVersion;
    final previousSubVersion = _subscriptionVersion;

    // Snapshot before possible mutation below — needed to detect first-failure
    // vs. ongoing-failure for backoff calculation.
    final previousStatus = _lastStatus;

    final currentStatus = await internetStatus;

    if (!_statusController.hasListener ||
        _subscriptionVersion != previousSubVersion) {
      return;
    }

    if (_lastStatus != currentStatus) {
      _lastStatus = currentStatus;
      _statusController.add(currentStatus);
    }

    // If setIntervalAndResetTimer ran (or a listener cancelled) while the
    // check above was running, it already updated the backoff state and
    // scheduled its own timer. Touching that state or overwriting
    // [_timerHandle] here would silently undo what it just set up, and would
    // leave its timer running with nothing tracking it.
    if (_timerVersion != timerVersion || _timerHandle != null) return;

    Duration nextDelay;
    final options = backoffOptions;
    if (options == null) {
      nextDelay = _checkInterval;
    } else if (currentStatus == InternetStatus.connected) {
      _currentBackoffDelay = options.resolveInitialDelay(_checkInterval);
      nextDelay = _checkInterval;
    } else {
      // A failure is either the first in a new streak — previousStatus is
      // null (first ever poll) or connected, or _backoffNeedsReset was set
      // by setIntervalAndResetTimer/a new subscription — or an ongoing
      // streak, in which case the delay keeps growing.
      final isFirstFailure =
          previousStatus != InternetStatus.disconnected || _backoffNeedsReset;
      _backoffNeedsReset = false;
      _currentBackoffDelay = options.nextDelay(
        current: _currentBackoffDelay,
        isFirstFailure: isFirstFailure,
        checkInterval: _checkInterval,
      );
      nextDelay = _currentBackoffDelay;
    }

    _timerHandle = Timer(nextDelay, _maybeEmitStatusUpdate);
  }

  /// Handles cancellation of status change events.
  ///
  /// Cancels the timer and resets the last status.
  Future<void> _handleStatusChangeCancel() async {
    _subscriptionVersion++;
    _timerVersion++;
    _timerHandle?.cancel();
    _timerHandle = null;
    _lastStatus = null;
    _backoffNeedsReset = false;
    if (backoffOptions != null) {
      _currentBackoffDelay =
          backoffOptions!.resolveInitialDelay(_checkInterval);
    }
    await _triggerSubscription?.cancel();
    _triggerSubscription = null;
  }

  /// The result of the last attempt to check the internet status.
  InternetStatus? get lastTryResults => _lastStatus;

  /// Stream that emits internet connection status changes.
  Stream<InternetStatus> get onStatusChange async* {
    if (_lastStatus != null) {
      yield _lastStatus!;
    }
    yield* _statusController.stream;
  }

  /// Connectivity subscription.
  StreamSubscription? _triggerSubscription;

  /// Starts listening to trigger events from [triggerStream].
  void _startListeningToTriggerEvents() {
    if (_triggerSubscription != null) return;
    if (triggerStream == null) return;

    _triggerSubscription = triggerStream!.listen(
      (_) => _maybeEmitStatusUpdate(),
      onError: (_, __) {},
    );
  }

  /// Disposes of the resources used by this instance.
  ///
  /// This method should be called when the instance created by
  /// [InternetConnection.createInstance] is no longer needed to free up
  /// resources.
  ///
  /// ### Important:
  /// Do not call this method on the singleton instance. Calling this method on
  /// the singleton instance will affect all parts of the application that rely
  /// on it. Use with caution.
  Future<void> dispose() async {
    await _handleStatusChangeCancel();
    await _statusController.close();
    _httpClient.close();
  }
}
