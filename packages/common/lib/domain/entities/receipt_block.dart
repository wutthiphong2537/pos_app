import 'receipt_layout.dart';

/// One ordered block in a sale receipt layout (synced from web `settings/receipt`).
class ReceiptBlock {
  const ReceiptBlock({
    required this.id,
    required this.type,
    this.visible = true,
    this.align = 'left',
    this.fontScale = 1.0,
    this.bold = false,
    this.props = const {},
  });

  final String id;
  final String type;
  final bool visible;

  /// `'left'` | `'center'` | `'right'`
  final String align;
  final double fontScale;
  final bool bold;
  final Map<String, dynamic> props;

  bool boolProp(String key, {bool fallback = true}) {
    final value = props[key];
    return value is bool ? value : fallback;
  }

  String stringProp(String key, {String fallback = ''}) {
    final value = props[key];
    return value is String ? value : fallback;
  }

  int intProp(String key, {int fallback = 1}) {
    final value = props[key];
    return value is num ? value.toInt() : fallback;
  }

  factory ReceiptBlock.fromJson(Map<String, dynamic> json, {int index = 0}) {
    final type = json['type'] as String? ?? 'text';
    final rawProps = json['props'];
    return ReceiptBlock(
      id: (json['id'] as String?)?.isNotEmpty == true
          ? json['id'] as String
          : '${type}_$index',
      type: type,
      visible: json['visible'] as bool? ?? true,
      align: switch (json['align'] as String?) {
        'center' => 'center',
        'right' => 'right',
        _ => 'left',
      },
      fontScale: ((json['fontScale'] as num?)?.toDouble() ?? 1.0).clamp(0.5, 2.0),
      bold: json['bold'] as bool? ?? false,
      props: rawProps is Map
          ? Map<String, dynamic>.from(rawProps)
          : const {},
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'visible': visible,
        'align': align,
        'fontScale': fontScale,
        'bold': bold,
        'props': props,
      };
}

/// Converts legacy [ReceiptLayout] flags into ordered [ReceiptBlock]s.
List<ReceiptBlock> blocksFromLegacyReceiptLayout(ReceiptLayout layout) => [
      ReceiptBlock(
        id: 'storeHeader',
        type: 'storeHeader',
        align: 'center',
        fontScale: layout.headerFontScale >= 1.2 ? 1.3 : 1.0,
        bold: true,
        props: const {
          'showBranch': true,
          'showAddress': true,
          'showPhone': true,
          'showTaxId': true,
        },
      ),
      ReceiptBlock(
        id: 'documentTitle',
        type: 'documentTitle',
        align: 'center',
        bold: true,
        props: {'label': layout.label('documentTitle')},
      ),
      ReceiptBlock(
        id: 'headerText',
        type: 'headerText',
        visible: layout.headerText.trim().isNotEmpty,
        align: 'center',
        props: {'content': layout.headerText},
      ),
      const ReceiptBlock(
        id: 'divider_top',
        type: 'divider',
        align: 'center',
        props: {'style': '-'},
      ),
      ReceiptBlock(
        id: 'billMeta',
        type: 'billMeta',
        props: {
          'showSaleNo': true,
          'showDate': true,
          'showCashier': layout.showCashier,
          'showMember': true,
          'showMemberCode': true,
          'showQueue': layout.showQueueNumber,
        },
      ),
      const ReceiptBlock(
        id: 'divider_items',
        type: 'divider',
        align: 'center',
        props: {'style': '-'},
      ),
      ReceiptBlock(
        id: 'items',
        type: 'items',
        fontScale: layout.itemFontScale,
        props: {
          'showFullProductName': layout.showFullProductName,
          'showProductCode': layout.showProductCode,
          'showUnit': layout.showUnit,
        },
      ),
      ReceiptBlock(
        id: 'itemSummary',
        type: 'itemSummary',
        visible: layout.showItemSummary,
      ),
      const ReceiptBlock(id: 'discounts', type: 'discounts'),
      const ReceiptBlock(
        id: 'divider_totals',
        type: 'divider',
        align: 'center',
        props: {'style': '-'},
      ),
      ReceiptBlock(
        id: 'totals',
        type: 'totals',
        fontScale: layout.totalFontScale >= 1.1 ? 1.3 : 1.0,
        bold: true,
        props: {'showVatBreakdown': layout.showVatBreakdown},
      ),
      ReceiptBlock(
        id: 'payment',
        type: 'payment',
        props: {
          'showPaymentMethod': layout.showPaymentMethod,
          'showReceived': true,
          'showChange': layout.showChange,
        },
      ),
      const ReceiptBlock(
        id: 'divider_footer',
        type: 'divider',
        align: 'center',
        props: {'style': '-'},
      ),
      ReceiptBlock(
        id: 'footerText',
        type: 'footerText',
        align: 'center',
        fontScale: layout.footerFontScale,
        props: {
          'content': layout.footerText.trim().isEmpty
              ? layout.label('thanks')
              : layout.footerText.trim(),
        },
      ),
      ReceiptBlock(
        id: 'billBarcode',
        type: 'billBarcode',
        visible: layout.showBillBarcode,
        align: 'center',
      ),
      ReceiptBlock(
        id: 'qr',
        type: 'qr',
        visible: layout.qrPayload.trim().isNotEmpty,
        align: 'center',
        props: {'payload': layout.qrPayload},
      ),
    ];

/// Converts legacy money-service / transfer [ReceiptLayout] flags into blocks.
List<ReceiptBlock> blocksFromLegacyMoneyServiceLayout(
  ReceiptLayout layout, {
  required bool isTransfer,
}) => [
      ReceiptBlock(
        id: 'documentTitle',
        type: 'documentTitle',
        align: 'center',
        bold: true,
        props: {'label': layout.label('documentTitle')},
      ),
      const ReceiptBlock(
        id: 'storeHeader',
        type: 'storeHeader',
        align: 'center',
        fontScale: 1.3,
        bold: true,
        props: {
          'showBranch': false,
          'showAddress': false,
          'showPhone': false,
          'showTaxId': false,
        },
      ),
      ReceiptBlock(
        id: 'headerText',
        type: 'headerText',
        visible: layout.headerText.trim().isNotEmpty,
        align: 'center',
        props: {'content': layout.headerText},
      ),
      ReceiptBlock(
        id: 'msOrderMeta',
        type: 'msOrderMeta',
        props: {
          'showOrderNo': true,
          'showDate': true,
          'showCashier': layout.showCashier,
        },
      ),
      const ReceiptBlock(
        id: 'divider_top',
        type: 'divider',
        align: 'center',
        props: {'style': '-'},
      ),
      ReceiptBlock(
        id: 'msServiceSummary',
        type: 'msServiceSummary',
        props: {'showPaymentMethod': layout.showPaymentMethod},
      ),
      ReceiptBlock(
        id: isTransfer ? 'msTransferDetail' : 'msTopupDetail',
        type: isTransfer ? 'msTransferDetail' : 'msTopupDetail',
      ),
      const ReceiptBlock(id: 'msNote', type: 'msNote'),
      ReceiptBlock(
        id: 'billBarcode',
        type: 'billBarcode',
        visible: layout.showBillBarcode,
        align: 'center',
      ),
      const ReceiptBlock(
        id: 'divider_footer',
        type: 'divider',
        align: 'center',
        props: {'style': '-'},
      ),
      ReceiptBlock(
        id: 'footerText',
        type: 'footerText',
        align: 'center',
        fontScale: layout.footerFontScale,
        props: {
          'content': layout.footerText.trim().isEmpty
              ? layout.label('thanks')
              : layout.footerText.trim(),
        },
      ),
      ReceiptBlock(
        id: 'qr',
        type: 'qr',
        visible: layout.qrPayload.trim().isNotEmpty,
        align: 'center',
        props: {'payload': layout.qrPayload},
      ),
    ];
