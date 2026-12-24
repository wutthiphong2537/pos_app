import 'receipt_block.dart';

/// Receipt layout options synced from web `settings/receipt`.
class ReceiptLayout {
  const ReceiptLayout({
    this.labels = const {},
    this.blocks = const [],
    this.showQueueNumber = false,
    this.showBillBarcode = false,
    this.autoPrintOnSale = false,
    this.showFullProductName = true,
    this.showProductCode = false,
    this.showItemSummary = true,
    this.showUnit = true,
    this.showCashier = true,
    this.showPaymentMethod = true,
    this.showChange = true,
    this.showVatBreakdown = false,
    this.headerText = '',
    this.footerText = 'ขอบคุณที่ใช้บริการ',
    this.qrPayload = '',
    this.copies = 1,
    this.cutPaper = true,
    this.openDrawerOnCash = true,
    this.headerFontScale = 1.2,
    this.itemFontScale = 1.0,
    this.totalFontScale = 1.1,
    this.footerFontScale = 1.0,
    this.bottomFeedPx = 100,
  });

  /// Editable label strings keyed like POSPOS text tab (subset).
  final Map<String, String> labels;
  final List<ReceiptBlock> blocks;

  List<ReceiptBlock> get effectiveSaleBlocks =>
      blocks.isNotEmpty ? blocks : blocksFromLegacyReceiptLayout(this);

  List<ReceiptBlock> get effectiveMoneyServiceBlocks => blocks.isNotEmpty
      ? blocks
      : blocksFromLegacyMoneyServiceLayout(this, isTransfer: false);

  List<ReceiptBlock> get effectiveTransferBlocks => blocks.isNotEmpty
      ? blocks
      : blocksFromLegacyMoneyServiceLayout(this, isTransfer: true);

  final bool showQueueNumber;
  final bool showBillBarcode;
  final bool autoPrintOnSale;
  final bool showFullProductName;
  final bool showProductCode;
  final bool showItemSummary;
  final bool showUnit;
  final bool showCashier;
  final bool showPaymentMethod;
  final bool showChange;
  final bool showVatBreakdown;
  final String headerText;
  final String footerText;
  final String qrPayload;
  final int copies;
  final bool cutPaper;
  final bool openDrawerOnCash;
  final double headerFontScale;
  final double itemFontScale;
  final double totalFontScale;
  final double footerFontScale;
  final int bottomFeedPx;

  static const defaultLabels = <String, String>{
    'documentTitle': 'ใบเสร็จรับเงิน',
    'saleNo': 'เลขที่',
    'date': 'วันที่',
    'total': 'รวม',
    'payment': 'ช่องทาง',
    'received': 'รับเงิน',
    'change': 'เงินทอน',
    'cashier': 'พนักงาน',
    'member': 'สมาชิก',
    'memberCode': 'รหัสสมาชิก',
    'itemSummary': 'รายการ',
    'thanks': 'ขอบคุณที่ใช้บริการ',
    'principal': 'ยอด',
    'fee': 'ค่าบริการ',
    'serviceType': 'ประเภท',
    'phone': 'เบอร์',
    'carrier': 'ค่าย',
    'bankName': 'ธนาคาร',
    'bankAccount': 'เลขบัญชี',
    'note': 'หมายเหตุ',
  };

  static const moneyServiceDefaultLabels = <String, String>{
    'documentTitle': 'สลิปเติมเงิน',
    'saleNo': 'เลขที่',
    'date': 'วันที่',
    'total': 'รวมชำระ',
    'payment': 'ชำระ',
    'received': 'รับเงิน',
    'change': 'เงินทอน',
    'cashier': 'พนักงาน',
    'member': 'สมาชิก',
    'memberCode': 'รหัสสมาชิก',
    'itemSummary': 'รายการ',
    'thanks': 'ยืนยันแล้ว',
    'principal': 'ยอด',
    'fee': 'ค่าบริการ',
    'serviceType': 'ประเภท',
    'phone': 'เบอร์',
    'carrier': 'ค่าย',
    'bankName': 'ธนาคาร',
    'bankAccount': 'เลขบัญชี',
    'note': 'หมายเหตุ',
  };

  static const transferDefaultLabels = <String, String>{
    'documentTitle': 'สลิปโอนเงิน',
    'saleNo': 'เลขที่',
    'date': 'วันที่',
    'total': 'รวมชำระ',
    'payment': 'ชำระ',
    'received': 'รับเงิน',
    'change': 'เงินทอน',
    'cashier': 'พนักงาน',
    'member': 'สมาชิก',
    'memberCode': 'รหัสสมาชิก',
    'itemSummary': 'รายการ',
    'thanks': 'ยืนยันแล้ว',
    'principal': 'ยอด',
    'fee': 'ค่าบริการ',
    'serviceType': 'ประเภท',
    'phone': 'เบอร์',
    'carrier': 'ค่าย',
    'bankName': 'ธนาคาร',
    'bankAccount': 'เลขบัญชี',
    'note': 'หมายเหตุ',
  };

  String label(String key) =>
      labels[key] ??
      moneyServiceDefaultLabels[key] ??
      transferDefaultLabels[key] ??
      defaultLabels[key] ??
      key;

  factory ReceiptLayout.defaults() => const ReceiptLayout(labels: defaultLabels);

  factory ReceiptLayout.moneyServiceDefaults() => const ReceiptLayout(
        labels: moneyServiceDefaultLabels,
        autoPrintOnSale: true,
        showFullProductName: false,
        showItemSummary: false,
        showUnit: false,
        showChange: false,
        footerText: 'ยืนยันแล้ว',
        bottomFeedPx: 80,
      );

  factory ReceiptLayout.transferDefaults() => const ReceiptLayout(
        labels: transferDefaultLabels,
        autoPrintOnSale: true,
        showFullProductName: false,
        showItemSummary: false,
        showUnit: false,
        showChange: false,
        footerText: 'ยืนยันแล้ว',
        bottomFeedPx: 80,
      );

  factory ReceiptLayout.fromJson(Map<String, dynamic> json) {
    final rawLabels = json['labels'];
    final labels = <String, String>{...defaultLabels};
    if (rawLabels is Map) {
      for (final entry in rawLabels.entries) {
        labels['${entry.key}'] = '${entry.value}';
      }
    }
    final rawBlocks = json['blocks'];
    final blocks = <ReceiptBlock>[];
    if (rawBlocks is List) {
      for (var i = 0; i < rawBlocks.length; i++) {
        final item = rawBlocks[i];
        if (item is Map) {
          blocks.add(
            ReceiptBlock.fromJson(Map<String, dynamic>.from(item), index: i),
          );
        }
      }
    }
    return ReceiptLayout(
      labels: labels,
      blocks: blocks,
      showQueueNumber: json['showQueueNumber'] as bool? ?? false,
      showBillBarcode: json['showBillBarcode'] as bool? ?? false,
      autoPrintOnSale: json['autoPrintOnSale'] as bool? ?? false,
      showFullProductName: json['showFullProductName'] as bool? ?? true,
      showProductCode: json['showProductCode'] as bool? ?? false,
      showItemSummary: json['showItemSummary'] as bool? ?? true,
      showUnit: json['showUnit'] as bool? ?? true,
      showCashier: json['showCashier'] as bool? ?? true,
      showPaymentMethod: json['showPaymentMethod'] as bool? ?? true,
      showChange: json['showChange'] as bool? ?? true,
      showVatBreakdown: json['showVatBreakdown'] as bool? ?? false,
      headerText: json['headerText'] as String? ?? '',
      footerText: json['footerText'] as String? ?? 'ขอบคุณที่ใช้บริการ',
      qrPayload: json['qrPayload'] as String? ?? '',
      copies: (json['copies'] as num?)?.toInt().clamp(1, 3) ?? 1,
      cutPaper: json['cutPaper'] as bool? ?? true,
      openDrawerOnCash: json['openDrawerOnCash'] as bool? ?? true,
      headerFontScale: (json['headerFontScale'] as num?)?.toDouble() ?? 1.2,
      itemFontScale: (json['itemFontScale'] as num?)?.toDouble() ?? 1.0,
      totalFontScale: (json['totalFontScale'] as num?)?.toDouble() ?? 1.1,
      footerFontScale: (json['footerFontScale'] as num?)?.toDouble() ?? 1.0,
      bottomFeedPx: (json['bottomFeedPx'] as num?)?.toInt() ?? 100,
    );
  }

  Map<String, dynamic> toJson() => {
        'labels': labels,
        if (blocks.isNotEmpty)
          'blocks': blocks.map((b) => b.toJson()).toList(growable: false),
        'showQueueNumber': showQueueNumber,
        'showBillBarcode': showBillBarcode,
        'autoPrintOnSale': autoPrintOnSale,
        'showFullProductName': showFullProductName,
        'showProductCode': showProductCode,
        'showItemSummary': showItemSummary,
        'showUnit': showUnit,
        'showCashier': showCashier,
        'showPaymentMethod': showPaymentMethod,
        'showChange': showChange,
        'showVatBreakdown': showVatBreakdown,
        'headerText': headerText,
        'footerText': footerText,
        'qrPayload': qrPayload,
        'copies': copies,
        'cutPaper': cutPaper,
        'openDrawerOnCash': openDrawerOnCash,
        'headerFontScale': headerFontScale,
        'itemFontScale': itemFontScale,
        'totalFontScale': totalFontScale,
        'footerFontScale': footerFontScale,
        'bottomFeedPx': bottomFeedPx,
      };

  ReceiptLayout copyWith({
    Map<String, String>? labels,
    List<ReceiptBlock>? blocks,
    bool? showQueueNumber,
    bool? showBillBarcode,
    bool? autoPrintOnSale,
    bool? showFullProductName,
    bool? showProductCode,
    bool? showItemSummary,
    bool? showUnit,
    bool? showCashier,
    bool? showPaymentMethod,
    bool? showChange,
    bool? showVatBreakdown,
    String? headerText,
    String? footerText,
    String? qrPayload,
    int? copies,
    bool? cutPaper,
    bool? openDrawerOnCash,
    double? headerFontScale,
    double? itemFontScale,
    double? totalFontScale,
    double? footerFontScale,
    int? bottomFeedPx,
  }) {
    return ReceiptLayout(
      labels: labels ?? this.labels,
      blocks: blocks ?? this.blocks,
      showQueueNumber: showQueueNumber ?? this.showQueueNumber,
      showBillBarcode: showBillBarcode ?? this.showBillBarcode,
      autoPrintOnSale: autoPrintOnSale ?? this.autoPrintOnSale,
      showFullProductName: showFullProductName ?? this.showFullProductName,
      showProductCode: showProductCode ?? this.showProductCode,
      showItemSummary: showItemSummary ?? this.showItemSummary,
      showUnit: showUnit ?? this.showUnit,
      showCashier: showCashier ?? this.showCashier,
      showPaymentMethod: showPaymentMethod ?? this.showPaymentMethod,
      showChange: showChange ?? this.showChange,
      showVatBreakdown: showVatBreakdown ?? this.showVatBreakdown,
      headerText: headerText ?? this.headerText,
      footerText: footerText ?? this.footerText,
      qrPayload: qrPayload ?? this.qrPayload,
      copies: copies ?? this.copies,
      cutPaper: cutPaper ?? this.cutPaper,
      openDrawerOnCash: openDrawerOnCash ?? this.openDrawerOnCash,
      headerFontScale: headerFontScale ?? this.headerFontScale,
      itemFontScale: itemFontScale ?? this.itemFontScale,
      totalFontScale: totalFontScale ?? this.totalFontScale,
      footerFontScale: footerFontScale ?? this.footerFontScale,
      bottomFeedPx: bottomFeedPx ?? this.bottomFeedPx,
    );
  }
}
