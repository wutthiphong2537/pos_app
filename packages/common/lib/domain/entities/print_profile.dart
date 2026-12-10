import 'price_tag_layout.dart';
import 'print_document_kind.dart';
import 'receipt_layout.dart';
import 'shelf_tag_layout.dart';

class PrintProfile {
  const PrintProfile({
    required this.id,
    required this.name,
    required this.kind,
    required this.isActive,
    required this.updatedAt,
    this.syncStatus = 'synced',
    this.receiptLayout,
    this.priceTagLayout,
    this.shelfTagLayout,
  });

  final String id;
  final String name;
  final PrintDocumentKind kind;
  final bool isActive;
  final DateTime updatedAt;

  /// Local ↔ Firestore (`settings/receipt`) — `synced` | `pending`.
  final String syncStatus;
  final ReceiptLayout? receiptLayout;
  final PriceTagLayout? priceTagLayout;
  final ShelfTagLayout? shelfTagLayout;

  bool get isPendingSync => syncStatus == 'pending';

  factory PrintProfile.seed(PrintDocumentKind kind, {required String id}) {
    final now = DateTime.now().toUtc();
    return PrintProfile(
      id: id,
      name: 'ค่าเริ่มต้น',
      kind: kind,
      isActive: true,
      updatedAt: now,
      syncStatus: 'synced',
      receiptLayout: kind.usesReceiptLayout
          ? switch (kind) {
              PrintDocumentKind.moneyServiceSlip =>
                ReceiptLayout.moneyServiceDefaults(),
              PrintDocumentKind.transferSlip =>
                ReceiptLayout.transferDefaults(),
              _ => ReceiptLayout.defaults(),
            }
          : null,
      priceTagLayout:
          kind == PrintDocumentKind.priceTag ? PriceTagLayout.defaults() : null,
      shelfTagLayout:
          kind == PrintDocumentKind.shelfTag ? ShelfTagLayout.defaults() : null,
    );
  }

  factory PrintProfile.fromJson(Map<String, dynamic> json) {
    final kind = PrintDocumentKind.tryParse(json['kind'] as String?) ??
        PrintDocumentKind.receipt;
    return PrintProfile(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'ไม่มีชื่อ',
      kind: kind,
      isActive: json['isActive'] as bool? ?? false,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now().toUtc(),
      syncStatus: json['syncStatus'] as String? ?? 'synced',
      receiptLayout: json['receiptLayout'] is Map<String, dynamic>
          ? ReceiptLayout.fromJson(
              json['receiptLayout'] as Map<String, dynamic>,
            )
          : switch (kind) {
              PrintDocumentKind.receipt => ReceiptLayout.defaults(),
              PrintDocumentKind.moneyServiceSlip =>
                ReceiptLayout.moneyServiceDefaults(),
              PrintDocumentKind.transferSlip =>
                ReceiptLayout.transferDefaults(),
              _ => null,
            },
      priceTagLayout: json['priceTagLayout'] is Map<String, dynamic>
          ? PriceTagLayout.fromJson(
              json['priceTagLayout'] as Map<String, dynamic>,
            )
          : kind == PrintDocumentKind.priceTag
              ? PriceTagLayout.defaults()
              : null,
      shelfTagLayout: json['shelfTagLayout'] is Map<String, dynamic>
          ? ShelfTagLayout.fromJson(
              json['shelfTagLayout'] as Map<String, dynamic>,
            )
          : kind == PrintDocumentKind.shelfTag
              ? ShelfTagLayout.defaults()
              : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kind': kind.name,
        'isActive': isActive,
        'updatedAt': updatedAt.toIso8601String(),
        'syncStatus': syncStatus,
        if (receiptLayout != null) 'receiptLayout': receiptLayout!.toJson(),
        if (priceTagLayout != null) 'priceTagLayout': priceTagLayout!.toJson(),
        if (shelfTagLayout != null) 'shelfTagLayout': shelfTagLayout!.toJson(),
      };

  PrintProfile copyWith({
    String? id,
    String? name,
    PrintDocumentKind? kind,
    bool? isActive,
    DateTime? updatedAt,
    String? syncStatus,
    ReceiptLayout? receiptLayout,
    PriceTagLayout? priceTagLayout,
    ShelfTagLayout? shelfTagLayout,
  }) {
    return PrintProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      receiptLayout: receiptLayout ?? this.receiptLayout,
      priceTagLayout: priceTagLayout ?? this.priceTagLayout,
      shelfTagLayout: shelfTagLayout ?? this.shelfTagLayout,
    );
  }
}
