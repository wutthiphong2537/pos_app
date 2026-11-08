import 'package:equatable/equatable.dart';

class LocationCountItemEntity extends Equatable {
  const LocationCountItemEntity({
    required this.productId,
    required this.name,
    required this.barcode,
    required this.expectedQty,
    required this.countedQty,
    required this.tracksExpiry,
  });

  final String productId;
  final String name;
  final String? barcode;
  final int expectedQty;
  final int countedQty;
  final bool tracksExpiry;

  bool get hasDifference => countedQty != expectedQty;

  LocationCountItemEntity copyWith({
    int? countedQty,
  }) =>
      LocationCountItemEntity(
        productId: productId,
        name: name,
        barcode: barcode,
        expectedQty: expectedQty,
        countedQty: countedQty ?? this.countedQty,
        tracksExpiry: tracksExpiry,
      );

  @override
  List<Object?> get props => [
        productId,
        name,
        barcode,
        expectedQty,
        countedQty,
        tracksExpiry,
      ];
}
