import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/crash/app_error_reporter.dart';
import 'package:rahhala_app/core/localization/app_messages.dart';
import 'package:rahhala_app/core/startup/app_bootstrap_service.dart';
import 'package:rahhala_app/core/update/app_update_service.dart';

abstract class AppBootstrapState extends Equatable {
  const AppBootstrapState();

  @override
  List<Object?> get props => [];
}

class AppBootstrapInitial extends AppBootstrapState {
  const AppBootstrapInitial();
}

class AppBootstrapLoading extends AppBootstrapState {
  const AppBootstrapLoading();
}

class AppBootstrapReady extends AppBootstrapState {
  const AppBootstrapReady(this.result);

  final BootstrapResult result;

  @override
  List<Object?> get props => [result];
}

/// The app cannot be used now: this version is too old, or the backend is
/// being worked on.
class AppBootstrapBlocked extends AppBootstrapState {
  const AppBootstrapBlocked(this.status);

  final AppUpdateStatus status;

  @override
  List<Object?> get props => [status];
}

class AppBootstrapError extends AppBootstrapState {
  const AppBootstrapError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class AppBootstrapCubit extends Cubit<AppBootstrapState> {
  AppBootstrapCubit({
    required AppBootstrapService service,
    required AppUpdateService updates,
    this.minimumSplashDuration = const Duration(milliseconds: 1200),
  })  : _service = service,
        _updates = updates,
        super(const AppBootstrapInitial());

  final AppBootstrapService _service;
  final AppUpdateService _updates;

  /// Shortest time the splash stays visible, so it doesn't just flash.
  /// It runs at the same time as initialization rather than adding to it.
  final Duration minimumSplashDuration;

  Future<void> initialize() async {
    emit(const AppBootstrapLoading());

    final minimumDisplay = Future<void>.delayed(minimumSplashDuration);
    // It answers at once when it is not set up, and never throws.
    final update = _updates.check();
    try {
      final result = await _service.initialize();
      final status = await update;
      await minimumDisplay;
      if (isClosed) return;
      emit(status.blocksApp
          ? AppBootstrapBlocked(status)
          : AppBootstrapReady(result));
    } catch (e, stackTrace) {
      AppErrorReporter.record(
        'AppBootstrapCubit: startup initialization failed',
        error: e,
        stackTrace: stackTrace,
      );
      await minimumDisplay;
      if (isClosed) return;
      emit(AppBootstrapError(AppMessages.current.errorUnknown));
    }
  }
}
