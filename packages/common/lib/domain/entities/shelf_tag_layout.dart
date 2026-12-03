class ShelfTagLayout {
  const ShelfTagLayout({
    this.gridColumns = 2,
    this.gridRows = 4,
    this.showName = true,
    this.showPrice = true,
    this.showBarcode = true,
    this.showSku = false,
    this.showLocationHint = false,
    this.largePrice = true,
  });

  final int gridColumns;
  final int gridRows;
  final bool showName;
  final bool showPrice;
  final bool showBarcode;
  final bool showSku;
  final bool showLocationHint;
  final bool largePrice;

  factory ShelfTagLayout.defaults() => const ShelfTagLayout();

  factory ShelfTagLayout.fromJson(Map<String, dynamic> json) {
    return ShelfTagLayout(
      gridColumns: (json['gridColumns'] as num?)?.toInt() ?? 2,
      gridRows: (json['gridRows'] as num?)?.toInt() ?? 4,
      showName: json['showName'] as bool? ?? true,
      showPrice: json['showPrice'] as bool? ?? true,
      showBarcode: json['showBarcode'] as bool? ?? true,
      showSku: json['showSku'] as bool? ?? false,
      showLocationHint: json['showLocationHint'] as bool? ?? false,
      largePrice: json['largePrice'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'gridColumns': gridColumns,
        'gridRows': gridRows,
        'showName': showName,
        'showPrice': showPrice,
        'showBarcode': showBarcode,
        'showSku': showSku,
        'showLocationHint': showLocationHint,
        'largePrice': largePrice,
      };

  ShelfTagLayout copyWith({
    int? gridColumns,
    int? gridRows,
    bool? showName,
    bool? showPrice,
    bool? showBarcode,
    bool? showSku,
    bool? showLocationHint,
    bool? largePrice,
  }) {
    return ShelfTagLayout(
      gridColumns: gridColumns ?? this.gridColumns,
      gridRows: gridRows ?? this.gridRows,
      showName: showName ?? this.showName,
      showPrice: showPrice ?? this.showPrice,
      showBarcode: showBarcode ?? this.showBarcode,
      showSku: showSku ?? this.showSku,
      showLocationHint: showLocationHint ?? this.showLocationHint,
      largePrice: largePrice ?? this.largePrice,
    );
  }
}
