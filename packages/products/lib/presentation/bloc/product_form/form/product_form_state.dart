import 'package:equatable/equatable.dart';

import '../../../../domain/entities/category_entity.dart';
import '../../../../domain/entities/product_entity.dart';

enum ProductFormFieldError {
  nameRequired,
  identifierRequired,
  priceInvalid,
  costInvalid,
  stockInvalid,
}

sealed class ProductFormState extends Equatable {
  const ProductFormState();

  @override
  List<Object?> get props => [];
}

final class ProductFormLoading extends ProductFormState {
  const ProductFormLoading();
}

final class ProductFormReady extends ProductFormState {
  const ProductFormReady({
    required this.productId,
    required this.name,
    required this.barcode,
    required this.sku,
    required this.categories,
    required this.unit,
    required this.price,
    required this.cost,
    required this.stock,
    required this.isEditing,
    this.selectedCategoryId,
    this.fieldError,
    this.imageLocalPath,
    this.pendingImagePath,
    this.removeImage = false,
    this.isQuickKey = false,
  });

  final String productId;
  final String name;
  final String barcode;
  final String sku;
  final List<CategoryEntity> categories;
  final String? selectedCategoryId;
  final String unit;
  final String price;
  final String cost;
  final String stock;
  final bool isEditing;
  final ProductFormFieldError? fieldError;
  final String? imageLocalPath;
  final String? pendingImagePath;
  final bool removeImage;
  final bool isQuickKey;

  String? get displayImagePath {
    if (removeImage) {
      return null;
    }
    return pendingImagePath ?? imageLocalPath;
  }

  bool get canSubmit => name.trim().isNotEmpty;

  ProductFormReady copyWith({
    String? name,
    String? barcode,
    String? sku,
    List<CategoryEntity>? categories,
    String? selectedCategoryId,
    bool clearSelectedCategory = false,
    String? unit,
    String? price,
    String? cost,
    String? stock,
    ProductFormFieldError? fieldError,
    bool clearFieldError = false,
    String? imageLocalPath,
    String? pendingImagePath,
    bool clearPendingImage = false,
    bool? removeImage,
    bool? isQuickKey,
  }) {
    return ProductFormReady(
      productId: productId,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      sku: sku ?? this.sku,
      categories: categories ?? this.categories,
      selectedCategoryId: clearSelectedCategory
          ? null
          : selectedCategoryId ?? this.selectedCategoryId,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      stock: stock ?? this.stock,
      isEditing: isEditing,
      fieldError: clearFieldError ? null : fieldError ?? this.fieldError,
      imageLocalPath: imageLocalPath ?? this.imageLocalPath,
      pendingImagePath:
          clearPendingImage ? null : pendingImagePath ?? this.pendingImagePath,
      removeImage: removeImage ?? this.removeImage,
      isQuickKey: isQuickKey ?? this.isQuickKey,
    );
  }

  String? get selectedCategoryName {
    final id = selectedCategoryId;
    if (id == null) {
      return null;
    }

    for (final category in categories) {
      if (category.id == id) {
        return category.name;
      }
    }
    return null;
  }

  ProductEntity? toEntity() {
    final error = resolveProductFormFieldError(this);
    if (error != null) {
      return null;
    }

    final parsedPrice = double.parse(price.trim());
    final parsedCost = cost.trim().isEmpty ? null : double.parse(cost.trim());
    final parsedStock = int.parse(stock.trim());

    return ProductEntity(
      id: productId,
      barcode: barcode.trim().isEmpty ? null : barcode.trim(),
      sku: sku.trim().isEmpty ? null : sku.trim(),
      name: name.trim(),
      categoryId: selectedCategoryId,
      categoryName: selectedCategoryName,
      unit: unit.trim().isEmpty ? 'ชิ้น' : unit.trim(),
      price: parsedPrice,
      cost: parsedCost,
      stock: parsedStock,
      isActive: true,
      isQuickKey: isQuickKey,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        productId,
        name,
        barcode,
        sku,
        categories,
        selectedCategoryId,
        unit,
        price,
        cost,
        stock,
        isEditing,
        fieldError,
        imageLocalPath,
        pendingImagePath,
        removeImage,
        isQuickKey,
      ];
}

final class ProductFormFailure extends ProductFormState {
  const ProductFormFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

ProductFormFieldError? resolveProductFormFieldError(ProductFormReady state) {
  if (state.name.trim().isEmpty) {
    return ProductFormFieldError.nameRequired;
  }

  if (state.barcode.trim().isEmpty && state.sku.trim().isEmpty) {
    return ProductFormFieldError.identifierRequired;
  }

  final price = double.tryParse(state.price.trim());
  if (price == null || price < 0) {
    return ProductFormFieldError.priceInvalid;
  }

  if (state.cost.trim().isNotEmpty) {
    final cost = double.tryParse(state.cost.trim());
    if (cost == null || cost < 0) {
      return ProductFormFieldError.costInvalid;
    }
  }

  final stock = int.tryParse(state.stock.trim());
  if (stock == null || stock < 0) {
    return ProductFormFieldError.stockInvalid;
  }

  return null;
}
