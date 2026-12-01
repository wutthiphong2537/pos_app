import 'package:equatable/equatable.dart';

sealed class AppUpdateEvent extends Equatable {
  const AppUpdateEvent();

  @override
  List<Object?> get props => [];
}

final class AppUpdateCheckRequested extends AppUpdateEvent {
  const AppUpdateCheckRequested({this.silent = false});

  /// When true, offline / missing manifest does not emit Failure.
  final bool silent;

  @override
  List<Object?> get props => [silent];
}

final class AppUpdateInstallRequested extends AppUpdateEvent {
  const AppUpdateInstallRequested();
}

final class AppUpdateDismissed extends AppUpdateEvent {
  const AppUpdateDismissed();
}
