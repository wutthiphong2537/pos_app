import 'package:common/common.dart';

import '../../../domain/entities/product_entity.dart';
import '../../../domain/entities/shelf_label_print.dart';

sealed class ShelfLabelPrintState {
  const ShelfLabelPrintState();
}

final class ShelfLabelPrintLoading extends ShelfLabelPrintState {
  const ShelfLabelPrintLoading();
}

final class ShelfLabelPrintFailure extends ShelfLabelPrintState {
  const ShelfLabelPrintFailure(this.message);

  final String message;
}

final class ShelfLabelPrintReady extends ShelfLabelPrintState {
  const ShelfLabelPrintReady({
    required this.context,
    required this.products,
    required this.profileId,
    this.copies = const {},
    this.query = '',
    this.selectedOnly = false,
    this.previewId,
    this.busy = false,
    this.error,
  });

  final ShelfLabelPrintContext context;
  final List<ProductEntity> products;
  final String profileId;
  final Map<String, int> copies;
  final String query;
  final bool selectedOnly;
  final String? previewId;
  final bool busy;
  final String? error;

  ShelfLabelProfile get profile => context.settings.profileById(profileId);

  int copiesOf(String id) => copies[id] ?? 0;

  int get total => copies.values.fold(0, (sum, n) => sum + n);

  bool get overLimit => total > shelfLabelMaxTotal;

  int get pages {
    final perPage = profile.layout.sheet.perPage;
    return perPage == 0 ? 0 : (total / perPage).ceil();
  }

  List<ProductEntity> get visible {
    final q = query.trim().toLowerCase();
    return products.where((p) {
      if (selectedOnly && copiesOf(p.id) == 0) return false;
      return q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          (p.barcode?.toLowerCase().contains(q) ?? false) ||
          (p.sku?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  ShelfLabelData? get preview {
    final list = visible;
    final product =
        products.where((p) => p.id == previewId).firstOrNull ??
        list.firstOrNull;
    return product == null ? null : context.dataFor(product, profile.layout);
  }

  ShelfLabelPrintReady copyWith({
    String? profileId,
    Map<String, int>? copies,
    String? query,
    bool? selectedOnly,
    String? previewId,
    bool? busy,
    String? error,
  }) => ShelfLabelPrintReady(
    context: context,
    products: products,
    profileId: profileId ?? this.profileId,
    copies: copies ?? this.copies,
    query: query ?? this.query,
    selectedOnly: selectedOnly ?? this.selectedOnly,
    previewId: previewId ?? this.previewId,
    busy: busy ?? this.busy,
    error: error,
  );
}
