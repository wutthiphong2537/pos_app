import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

@lazySingleton
class SyncProductImageCache {
  HttpClient? _client;

  HttpClient get _http {
    return _client ??= HttpClient()
      ..connectionTimeout = const Duration(seconds: 15)
      ..idleTimeout = const Duration(seconds: 30);
  }

  Future<String?> persistFromUrl({
    required String productId,
    required String imageUrl,
  }) async {
    if (imageUrl.isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(imageUrl);
    if (uri == null || !uri.scheme.startsWith('http')) {
      return null;
    }

    try {
      final request = await _http.getUrl(uri);
      final response = await request.close().timeout(
        const Duration(seconds: 45),
      );
      if (response.statusCode != HttpStatus.ok) {
        return null;
      }

      final bytes = await response.fold<List<int>>(
        <int>[],
        (previous, element) => previous..addAll(element),
      );
      if (bytes.isEmpty) {
        return null;
      }

      final extension = _extensionFromUrl(uri);
      final directory = await _productDirectory(productId);
      await _clearImages(directory);

      final destination = File(p.join(directory.path, 'image$extension'));
      await destination.writeAsBytes(bytes, flush: true);
      return destination.path;
    } on Object {
      return null;
    }
  }

  String _extensionFromUrl(Uri uri) {
    final ext = p.extension(uri.path).toLowerCase();
    if (ext == '.jpeg' || ext == '.jpg') {
      return '.jpg';
    }
    if (ext == '.png' || ext == '.webp') {
      return ext;
    }
    return '.jpg';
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
}
