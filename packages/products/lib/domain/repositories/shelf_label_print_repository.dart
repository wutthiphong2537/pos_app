import 'package:common/common.dart';

import '../entities/shelf_label_print.dart';

abstract interface class ShelfLabelPrintRepository {
  Future<ShelfLabelPrintContext> loadContext();

  Future<void> output({
    required ShelfLabelLayout layout,
    required List<ShelfLabelPrintItem> items,
    required ShelfLabelOutput output,
  });
}
