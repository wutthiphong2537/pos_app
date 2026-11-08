import 'package:equatable/equatable.dart';

import 'location_count_item_entity.dart';

class LocationCountSessionEntity extends Equatable {
  const LocationCountSessionEntity({
    required this.locationId,
    required this.locationCode,
    required this.locationName,
    required this.items,
    this.zone,
  });

  final String locationId;
  final String locationCode;
  final String locationName;
  final String? zone;
  final List<LocationCountItemEntity> items;

  int get totalSkus => items.length;

  int get countedSkus =>
      items.where((item) => item.countedQty > 0).length;

  int get differenceCount =>
      items.where((item) => item.hasDifference).length;

  String get displayLabel => zone == null
      ? '$locationCode — $locationName'
      : '$locationCode — $locationName ($zone)';

  LocationCountSessionEntity copyWith({
    List<LocationCountItemEntity>? items,
  }) =>
      LocationCountSessionEntity(
        locationId: locationId,
        locationCode: locationCode,
        locationName: locationName,
        zone: zone,
        items: items ?? this.items,
      );

  @override
  List<Object?> get props => [
        locationId,
        locationCode,
        locationName,
        zone,
        items,
      ];
}
