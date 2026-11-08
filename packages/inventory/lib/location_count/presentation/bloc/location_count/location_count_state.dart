import 'package:equatable/equatable.dart';

import '../../../domain/entities/location_count_session_entity.dart';

sealed class LocationCountState extends Equatable {
  const LocationCountState();

  @override
  List<Object?> get props => [];
}

class LocationCountInitial extends LocationCountState {
  const LocationCountInitial();
}

class LocationCountLoading extends LocationCountState {
  const LocationCountLoading();
}

class LocationCountReady extends LocationCountState {
  const LocationCountReady({
    required this.session,
    this.highlightedProductId,
    this.isSubmitting = false,
    this.message,
  });

  final LocationCountSessionEntity session;
  final String? highlightedProductId;
  final bool isSubmitting;
  final String? message;

  LocationCountReady copyWith({
    LocationCountSessionEntity? session,
    String? highlightedProductId,
    bool? isSubmitting,
    String? message,
    bool clearMessage = false,
    bool clearHighlight = false,
  }) =>
      LocationCountReady(
        session: session ?? this.session,
        highlightedProductId:
            clearHighlight ? null : highlightedProductId ?? this.highlightedProductId,
        isSubmitting: isSubmitting ?? this.isSubmitting,
        message: clearMessage ? null : message ?? this.message,
      );

  @override
  List<Object?> get props => [
        session,
        highlightedProductId,
        isSubmitting,
        message,
      ];
}

class LocationCountFailure extends LocationCountState {
  const LocationCountFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class LocationCountSubmitSuccess extends LocationCountState {
  const LocationCountSubmitSuccess(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
