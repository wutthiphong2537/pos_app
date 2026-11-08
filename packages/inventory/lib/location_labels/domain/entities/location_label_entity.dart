import 'package:equatable/equatable.dart';

abstract final class LocationLabelPayload {
  static String forLocation(String locationId) => 'POSLOC:$locationId';
}

class LocationLabelEntity extends Equatable {
  const LocationLabelEntity({
    required this.locationId,
    required this.code,
    required this.name,
    this.zone,
  });

  final String locationId;
  final String code;
  final String name;
  final String? zone;

  String get qrPayload => LocationLabelPayload.forLocation(locationId);

  @override
  List<Object?> get props => [locationId, code, name, zone];
}
