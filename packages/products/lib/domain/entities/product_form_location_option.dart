class ProductFormLocationOption {
  const ProductFormLocationOption({
    required this.id,
    required this.code,
    required this.name,
    this.zone,
  });

  final String id;
  final String code;
  final String name;
  final String? zone;

  String get displayLabel =>
      zone == null ? '$code — $name' : '$code — $name ($zone)';
}
