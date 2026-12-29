import 'package:equatable/equatable.dart';

import '../../../../domain/entities/category_entity.dart';
import '../../../../domain/entities/product_entity.dart';
import '../../../../domain/entities/product_form_location_option.dart';

enum ProductFormFieldError {
  nameRequired,
  identifierRequired,
  priceInvalid,
  costInvalid,
  stockInvalid,
  expiryAlertDaysInvalid,
  defaultShelfLifeDaysInvalid,
  primaryLocationRequired,
  primaryLocationNotAllowed,
  cannotRemovePrimaryLocation,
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
    this.imageUrl,
    this.pendingImagePath,
    this.removeImage = false,
    this.isQuickKey = false,
    this.earnsPoints = true,
    this.tracksExpiry = false,
    this.expiryAlertDays = '7',
    this.defaultShelfLifeDays = '',
    this.storageLocations = const [],
    this.selectedAllowedLocationIds = const [],
    this.selectedPrimaryLocationId,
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
  final String? imageUrl;
  final String? pendingImagePath;
  final bool removeImage;
  final bool isQuickKey;
  final bool earnsPoints;
  final bool tracksExpiry;
  final String expiryAlertDays;
  final String defaultShelfLifeDays;
  final List<ProductFormLocationOption> storageLocations;
  final List<String> selectedAllowedLocationIds;
  final String? selectedPrimaryLocationId;

  String? get displayImagePath {
    if (removeImage) {
      return null;
    }
    return pendingImagePath ?? imageLocalPath;
  }

  String? get displayImageUrl {
    if (removeImage || pendingImagePath != null) {
      return null;
    }
    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) {
      return null;
    }
    return url;
  }

  bool get hasDisplayImage =>
      displayImagePath != null || displayImageUrl != null;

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
    String? imageUrl,
    String? pendingImagePath,
    bool clearPendingImage = false,
    bool? removeImage,
    bool? isQuickKey,
    bool? earnsPoints,
    bool? tracksExpiry,
    String? expiryAlertDays,
    String? defaultShelfLifeDays,
    List<ProductFormLocationOption>? storageLocations,
    List<String>? selectedAllowedLocationIds,
    String? selectedPrimaryLocationId,
    bool clearPrimaryLocation = false,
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
      imageUrl: imageUrl ?? this.imageUrl,
      pendingImagePath:
          clearPendingImage ? null : pendingImagePath ?? this.pendingImagePath,
      removeImage: removeImage ?? this.removeImage,
      isQuickKey: isQuickKey ?? this.isQuickKey,
      earnsPoints: earnsPoints ?? this.earnsPoints,
      tracksExpiry: tracksExpiry ?? this.tracksExpiry,
      expiryAlertDays: expiryAlertDays ?? this.expiryAlertDays,
      defaultShelfLifeDays:
          defaultShelfLifeDays ?? this.defaultShelfLifeDays,
      storageLocations: storageLocations ?? this.storageLocations,
      selectedAllowedLocationIds:
          selectedAllowedLocationIds ?? this.selectedAllowedLocationIds,
      selectedPrimaryLocationId: clearPrimaryLocation
          ? null
          : selectedPrimaryLocationId ?? this.selectedPrimaryLocationId,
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
    final parsedExpiryAlertDays = tracksExpiry && expiryAlertDays.trim().isNotEmpty
        ? int.parse(expiryAlertDays.trim())
        : null;
    final parsedShelfLife = defaultShelfLifeDays.trim().isEmpty
        ? null
        : int.parse(defaultShelfLifeDays.trim());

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
      earnsPoints: earnsPoints,
      tracksExpiry: tracksExpiry,
      expiryAlertDays: parsedExpiryAlertDays,
      defaultShelfLifeDays: parsedShelfLife,
      primaryLocationId: selectedPrimaryLocationId,
      allowedLocationIds: selectedAllowedLocationIds,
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
        imageUrl,
        pendingImagePath,
        removeImage,
        isQuickKey,
        earnsPoints,
        tracksExpiry,
        expiryAlertDays,
        defaultShelfLifeDays,
        storageLocations,
        selectedAllowedLocationIds,
        selectedPrimaryLocationId,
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
  if (!state.tracksExpiry && (stock == null || stock < 0)) {
    return ProductFormFieldError.stockInvalid;
  }

  if (state.tracksExpiry && state.expiryAlertDays.trim().isNotEmpty) {
    final alertDays = int.tryParse(state.expiryAlertDays.trim());
    if (alertDays == null || alertDays < 0) {
      return ProductFormFieldError.expiryAlertDaysInvalid;
    }
  }

  if (state.defaultShelfLifeDays.trim().isNotEmpty) {
    final shelfLife = int.tryParse(state.defaultShelfLifeDays.trim());
    if (shelfLife == null || shelfLife <= 0) {
      return ProductFormFieldError.defaultShelfLifeDaysInvalid;
    }
  }

  if (state.selectedAllowedLocationIds.isNotEmpty) {
    final primary = state.selectedPrimaryLocationId;
    if (primary == null || primary.isEmpty) {
      return ProductFormFieldError.primaryLocationRequired;
    }
    if (!state.selectedAllowedLocationIds.contains(primary)) {
      return ProductFormFieldError.primaryLocationNotAllowed;
    }
  }

  return null;
}
