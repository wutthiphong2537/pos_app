import 'package:injectable/injectable.dart';
import 'package:printing/printing.dart';

import '../../../domain/entities/storage_location_entity.dart';
import '../../data/location_labels_pdf_generator.dart';
import '../entities/location_label_entity.dart';

@injectable
class GenerateLocationLabelsPdfUseCase {
  GenerateLocationLabelsPdfUseCase(this._pdfGenerator);

  final LocationLabelsPdfGenerator _pdfGenerator;

  Future<void> call(List<StorageLocationEntity> locations) async {
    if (locations.isEmpty) {
      return;
    }

    final labels = locations
        .map(
          (location) => LocationLabelEntity(
            locationId: location.id,
            code: location.code,
            name: location.name,
            zone: location.zone,
          ),
        )
        .toList();

    final bytes = await _pdfGenerator.generate(labels);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'location-labels.pdf',
    );
  }
}
