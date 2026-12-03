class PriceTagLayout {
  const PriceTagLayout({
    this.gridColumns = 3,
    this.gridRows = 8,
    this.showName = true,
    this.showBarcode = true,
    this.showSku = true,
    this.showPrice = true,
    this.showUnit = true,
    this.showStoreName = true,
  });

  final int gridColumns;
  final int gridRows;
  final bool showName;
  final bool showBarcode;
  final bool showSku;
  final bool showPrice;
  final bool showUnit;
  final bool showStoreName;

  factory PriceTagLayout.defaults() => const PriceTagLayout();

  factory PriceTagLayout.fromJson(Map<String, dynamic> json) {
    return PriceTagLayout(
      gridColumns: (json['gridColumns'] as num?)?.toInt() ?? 3,
      gridRows: (json['gridRows'] as num?)?.toInt() ?? 8,
      showName: json['showName'] as bool? ?? true,
      showBarcode: json['showBarcode'] as bool? ?? true,
      showSku: json['showSku'] as bool? ?? true,
      showPrice: json['showPrice'] as bool? ?? true,
      showUnit: json['showUnit'] as bool? ?? true,
      showStoreName: json['showStoreName'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'gridColumns': gridColumns,
        'gridRows': gridRows,
        'showName': showName,
        'showBarcode': showBarcode,
        'showSku': showSku,
        'showPrice': showPrice,
        'showUnit': showUnit,
        'showStoreName': showStoreName,
      };

  PriceTagLayout copyWith({
    int? gridColumns,
    int? gridRows,
    bool? showName,
    bool? showBarcode,
    bool? showSku,
    bool? showPrice,
    bool? showUnit,
    bool? showStoreName,
  }) {
    return PriceTagLayout(
      gridColumns: gridColumns ?? this.gridColumns,
      gridRows: gridRows ?? this.gridRows,
      showName: showName ?? this.showName,
      showBarcode: showBarcode ?? this.showBarcode,
      showSku: showSku ?? this.showSku,
      showPrice: showPrice ?? this.showPrice,
      showUnit: showUnit ?? this.showUnit,
      showStoreName: showStoreName ?? this.showStoreName,
    );
  }
}
