import 'package:equatable/equatable.dart';

sealed class ReportsEvent extends Equatable {
  const ReportsEvent();

  @override
  List<Object?> get props => [];
}

final class ReportsStarted extends ReportsEvent {
  const ReportsStarted();
}

final class ReportsDateChanged extends ReportsEvent {
  const ReportsDateChanged(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}
