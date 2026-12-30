import '../../../domain/entities/product_entity.dart';
import '../../../domain/entities/shelf_label_print.dart';

sealed class ShelfLabelPrintEvent {
  const ShelfLabelPrintEvent();
}

final class ShelfLabelPrintStarted extends ShelfLabelPrintEvent {
  const ShelfLabelPrintStarted(this.products, {this.query = ''});

  final List<ProductEntity> products;
  final String query;
}

final class ShelfLabelProfileSelected extends ShelfLabelPrintEvent {
  const ShelfLabelProfileSelected(this.profileId);

  final String profileId;
}

final class ShelfLabelSearchChanged extends ShelfLabelPrintEvent {
  const ShelfLabelSearchChanged(this.query);

  final String query;
}

final class ShelfLabelSelectedOnlyToggled extends ShelfLabelPrintEvent {
  const ShelfLabelSelectedOnlyToggled();
}

final class ShelfLabelPreviewed extends ShelfLabelPrintEvent {
  const ShelfLabelPreviewed(this.productId);

  final String productId;
}

final class ShelfLabelCopiesChanged extends ShelfLabelPrintEvent {
  const ShelfLabelCopiesChanged(this.productId, this.copies);

  final String productId;
  final int copies;
}

/// Sets copies for every product currently listed.
final class ShelfLabelBulkCopiesChanged extends ShelfLabelPrintEvent {
  const ShelfLabelBulkCopiesChanged(this.copies);

  final int copies;
}

final class ShelfLabelPrintSubmitted extends ShelfLabelPrintEvent {
  const ShelfLabelPrintSubmitted(this.output);

  final ShelfLabelOutput output;
}
