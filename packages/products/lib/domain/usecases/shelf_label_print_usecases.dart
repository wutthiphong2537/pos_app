import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/shelf_label_print.dart';
import '../repositories/shelf_label_print_repository.dart';

@injectable
class LoadShelfLabelPrintContextUseCase {
  LoadShelfLabelPrintContextUseCase(this._repository);

  final ShelfLabelPrintRepository _repository;

  Future<ShelfLabelPrintContext> call() => _repository.loadContext();
}

@injectable
class PrintShelfLabelsUseCase {
  PrintShelfLabelsUseCase(this._repository);

  final ShelfLabelPrintRepository _repository;

  Future<void> call({
    required ShelfLabelLayout layout,
    required List<ShelfLabelPrintItem> items,
    required ShelfLabelOutput output,
  }) {
    final total = items.fold<int>(0, (sum, item) => sum + item.copies);
    if (total <= 0) throw StateError('เลือกสินค้าอย่างน้อย 1 รายการ');
    if (total > shelfLabelMaxTotal) {
      throw StateError('พิมพ์ได้ครั้งละไม่เกิน $shelfLabelMaxTotal ดวง');
    }
    return _repository.output(layout: layout, items: items, output: output);
  }
}
