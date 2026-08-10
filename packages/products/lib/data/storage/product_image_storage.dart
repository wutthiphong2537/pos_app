import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

@lazySingleton
class ProductImageStorage {
  Future<String> persistFromSource({
    required String productId,
    required String sourcePath,
  }) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw StateError('Image source not found: $sourcePath');
    }

    final extension = _normalizeExtension(p.extension(sourcePath));
    final directory = await _productDirectory(productId);
    await _clearImages(directory);

    final destination = File(p.join(directory.path, 'image$extension'));
    await source.copy(destination.path);
    return destination.path;
  }

  Future<void> deleteIfExists(String? localPath) async {
    if (localPath == null || localPath.isEmpty) {
      return;
    }

    final file = File(localPath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<Directory> _productDirectory(String productId) async {
    final root = await getApplicationSupportDirectory();
    final directory = Directory(p.join(root.path, 'product_images', productId));
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<void> _clearImages(Directory directory) async {
    if (!await directory.exists()) {
      return;
    }

    await for (final entity in directory.list()) {
      if (entity is File && p.basename(entity.path).startsWith('image')) {
        await entity.delete();
      }
    }
  }

  String _normalizeExtension(String extension) {
    if (extension.isEmpty) {
      return '.jpg';
    }
    return extension.toLowerCase();
  }
}
