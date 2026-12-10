import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Whether the device has a network connection: `true` = online.
///
/// Provided once at the app root next to `SettingsCubit`; the offline banner
/// in `HomeShell` listens to it.
///
/// [changes] defaults to `Connectivity().onConnectivityChanged`; tests (and
/// `TaskyApp` when nothing is given) pass their own stream. Note that a
/// connection to a network is not a guarantee that the server is reachable:
/// repositories still report failures with `RepositoryException`.
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit({
    Stream<List<ConnectivityResult>>? changes,
    bool initiallyOnline = true,
  }) : super(initiallyOnline) {
    _subscription = (changes ?? Connectivity().onConnectivityChanged).listen(
      (results) => emit(isOnline(results)),
      onError: addError,
    );
  }

  late final StreamSubscription<List<ConnectivityResult>> _subscription;

  /// Online when at least one interface is up (Wi-Fi, mobile, ethernet...).
  static bool isOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
