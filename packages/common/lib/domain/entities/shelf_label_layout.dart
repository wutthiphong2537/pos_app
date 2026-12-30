/// Shelf label design edited on the web (`settings/shelf_label`).
/// Mirrors `pos_web/src/features/shelfLabels/types`. Geometry is millimetres
/// from the label's top-left; font size is points.
library;

enum ShelfLabelElementType {
  name,
  price,
  unit,
  barcode,
  sku,
  storeName,
  location,
  category,
  printDate,
  promoPrice,
  promoGroup,
  promoName,
  promoSaving,
  promoEndsAt,
  text,
  box,
}

enum ShelfLabelAlign { left, center, right }

enum ShelfLabelVAlign { top, middle, bottom }

enum ShelfLabelVisibility { always, promo, noPromo }

const shelfLabelGroupLabels = {
  'farmer': 'เกษตรกร',
  'villager': 'ชาวบ้าน',
  'student': 'นักเรียน',
  'general': 'ทั่วไป',
};

double _num(Object? v, double fallback, double min, double max) =>
    (v is num && v.isFinite ? v.toDouble() : fallback).clamp(min, max);

bool _bool(Object? v, bool fallback) => v is bool ? v : fallback;

String _str(Object? v) => v is String ? v : '';

T _enum<T extends Enum>(List<T> values, Object? v, T fallback) {
  for (final value in values) {
    if (value.name == v) return value;
  }
  return fallback;
}

class ShelfLabelElement {
  const ShelfLabelElement({
    required this.type,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.id = '',
    this.fontSize = 9,
    this.bold = false,
    this.align = ShelfLabelAlign.left,
    this.vAlign = ShelfLabelVAlign.middle,
    this.maxLines = 1,
    this.autoFit = true,
    this.inverted = false,
    this.border = false,
    this.strike = false,
    this.prefix = '',
    this.suffix = '',
    this.text = '',
    this.visibility = ShelfLabelVisibility.always,
    this.showCode = true,
  });

  final String id;
  final ShelfLabelElementType type;
  final double x;
  final double y;
  final double w;
  final double h;
  final double fontSize;
  final bool bold;
  final ShelfLabelAlign align;
  final ShelfLabelVAlign vAlign;
  final int maxLines;
  final bool autoFit;
  final bool inverted;
  final bool border;
  final bool strike;
  final String prefix;
  final String suffix;
  final String text;
  final ShelfLabelVisibility visibility;
  final bool showCode;

  static ShelfLabelElement? tryParse(
    Map<String, dynamic> json,
    double width,
    double height,
  ) {
    final type = ShelfLabelElementType.values
        .where((t) => t.name == json['type'])
        .firstOrNull;
    if (type == null) return null;
    final w = _num(json['w'], 30, 0.2, width);
    final h = _num(json['h'], 6, 0.2, height);
    return ShelfLabelElement(
      id: _str(json['id']),
      type: type,
      x: _num(json['x'], 0, 0, width - w),
      y: _num(json['y'], 0, 0, height - h),
      w: w,
      h: h,
      fontSize: _num(json['fontSize'], 9, 4, 200),
      bold: _bool(json['bold'], false),
      align: _enum(ShelfLabelAlign.values, json['align'], ShelfLabelAlign.left),
      vAlign: _enum(
        ShelfLabelVAlign.values,
        json['vAlign'],
        ShelfLabelVAlign.middle,
      ),
      maxLines: _num(json['maxLines'], 1, 1, 5).round(),
      autoFit: _bool(json['autoFit'], true),
      inverted: _bool(json['inverted'], false),
      border: _bool(json['border'], false),
      strike: _bool(json['strike'], false),
      prefix: _str(json['prefix']),
      suffix: _str(json['suffix']),
      text: _str(json['text']),
      visibility: _enum(
        ShelfLabelVisibility.values,
        json['visibility'],
        ShelfLabelVisibility.always,
      ),
      showCode: _bool(json['showCode'], true),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'x': x,
    'y': y,
    'w': w,
    'h': h,
    'fontSize': fontSize,
    'bold': bold,
    'align': align.name,
    'vAlign': vAlign.name,
    'maxLines': maxLines,
    'autoFit': autoFit,
    'inverted': inverted,
    'border': border,
    'strike': strike,
    'prefix': prefix,
    'suffix': suffix,
    'text': text,
    'visibility': visibility.name,
    'showCode': showCode,
  };
}

/// A4 placement, centered on the page.
class ShelfLabelSheet {
  const ShelfLabelSheet({
    required this.columns,
    required this.rows,
    required this.offsetX,
    required this.offsetY,
  });

  static const pageWidth = 210.0;
  static const pageHeight = 297.0;

  final int columns;
  final int rows;
  final double offsetX;
  final double offsetY;

  int get perPage => columns * rows;
}

class ShelfLabelLayout {
  const ShelfLabelLayout({
    required this.elements,
    this.widthMm = 70,
    this.heightMm = 40,
    this.marginMm = 8,
    this.gapMm = 3,
    this.showBorder = true,
    this.alwaysDecimals = false,
    this.promoGroup = 'best',
  });

  /// Matches the web "classic" template; used until the web saves a design.
  static const fallback = ShelfLabelLayout(
    elements: [
      ShelfLabelElement(
        type: ShelfLabelElementType.name,
        x: 3,
        y: 2,
        w: 64,
        h: 10,
        fontSize: 11,
        bold: true,
        maxLines: 2,
        vAlign: ShelfLabelVAlign.top,
      ),
      ShelfLabelElement(
        type: ShelfLabelElementType.price,
        x: 24,
        y: 12,
        w: 43,
        h: 15,
        fontSize: 32,
        bold: true,
        prefix: '฿',
        align: ShelfLabelAlign.right,
      ),
      ShelfLabelElement(
        type: ShelfLabelElementType.unit,
        x: 40,
        y: 27,
        w: 27,
        h: 5,
        prefix: '/ ',
        align: ShelfLabelAlign.right,
      ),
      ShelfLabelElement(
        type: ShelfLabelElementType.barcode,
        x: 3,
        y: 26,
        w: 32,
        h: 11,
        fontSize: 7,
        align: ShelfLabelAlign.center,
      ),
      ShelfLabelElement(
        type: ShelfLabelElementType.location,
        x: 3,
        y: 14,
        w: 20,
        h: 5,
        fontSize: 8,
        bold: true,
      ),
      ShelfLabelElement(
        type: ShelfLabelElementType.printDate,
        x: 40,
        y: 33,
        w: 27,
        h: 4,
        fontSize: 6,
        align: ShelfLabelAlign.right,
      ),
    ],
  );

  final double widthMm;
  final double heightMm;
  final double marginMm;
  final double gapMm;
  final bool showBorder;
  final bool alwaysDecimals;

  /// `best` or one member group.
  final String promoGroup;
  final List<ShelfLabelElement> elements;

  factory ShelfLabelLayout.fromJson(Map<String, dynamic> json) {
    final width = _num(json['widthMm'], 70, 25, 200);
    final height = _num(json['heightMm'], 40, 15, 287);
    final group = _str(json['promoGroup']);
    final raw = json['elements'];
    return ShelfLabelLayout(
      widthMm: width,
      heightMm: height,
      marginMm: _num(json['marginMm'], 8, 0, 20),
      gapMm: _num(json['gapMm'], 3, 0, 10),
      showBorder: _bool(json['showBorder'], true),
      alwaysDecimals: json['priceFormat'] == 'decimals',
      promoGroup: shelfLabelGroupLabels.containsKey(group) ? group : 'best',
      elements: [
        if (raw is List)
          for (final item in raw.whereType<Map<dynamic, dynamic>>())
            ?ShelfLabelElement.tryParse(
              Map<String, dynamic>.from(item),
              width,
              height,
            ),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
    'widthMm': widthMm,
    'heightMm': heightMm,
    'marginMm': marginMm,
    'gapMm': gapMm,
    'showBorder': showBorder,
    'priceFormat': alwaysDecimals ? 'decimals' : 'auto',
    'promoGroup': promoGroup,
    'elements': [for (final e in elements) e.toJson()],
  };

  bool get usesPromo => elements.any(
    (e) =>
        e.type.name.startsWith('promo') ||
        e.visibility != ShelfLabelVisibility.always,
  );

  String get sizeLabel => '${_mm(widthMm)} × ${_mm(heightMm)} มม.';

  static String _mm(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  ShelfLabelSheet get sheet {
    int fit(double page, double size) {
      final n = ((page - marginMm * 2 + gapMm + 0.001) / (size + gapMm))
          .floor();
      return n < 0 ? 0 : n;
    }

    final columns = fit(ShelfLabelSheet.pageWidth, widthMm);
    final rows = fit(ShelfLabelSheet.pageHeight, heightMm);
    double offset(double page, int n, double size) =>
        (page - (n * size + (n > 0 ? n - 1 : 0) * gapMm)) / 2;
    return ShelfLabelSheet(
      columns: columns,
      rows: rows,
      offsetX: offset(ShelfLabelSheet.pageWidth, columns, widthMm),
      offsetY: offset(ShelfLabelSheet.pageHeight, rows, heightMm),
    );
  }
}

class ShelfLabelProfile {
  const ShelfLabelProfile({
    required this.id,
    required this.name,
    required this.layout,
  });

  final String id;
  final String name;
  final ShelfLabelLayout layout;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'layout': layout.toJson(),
  };
}

class ShelfLabelSettings {
  const ShelfLabelSettings({
    required this.activeProfileId,
    required this.profiles,
    this.fromWeb = true,
  });

  static const fallback = ShelfLabelSettings(
    activeProfileId: 'default',
    fromWeb: false,
    profiles: [
      ShelfLabelProfile(
        id: 'default',
        name: 'ค่าเริ่มต้น',
        layout: ShelfLabelLayout.fallback,
      ),
    ],
  );

  final String activeProfileId;
  final List<ShelfLabelProfile> profiles;
  final bool fromWeb;

  ShelfLabelProfile profileById(String? id) => profiles.firstWhere(
    (p) => p.id == id,
    orElse: () => profiles.firstWhere(
      (p) => p.id == activeProfileId,
      orElse: () => profiles.first,
    ),
  );

  ShelfLabelProfile get active => profileById(activeProfileId);

  factory ShelfLabelSettings.fromJson(Map<String, dynamic> json) {
    final raw = json['profiles'];
    final profiles = <ShelfLabelProfile>[];
    if (raw is List) {
      for (final item in raw.whereType<Map<dynamic, dynamic>>()) {
        final id = _str(item['id']);
        final layoutRaw = item['layout'];
        if (id.isEmpty || layoutRaw is! Map) continue;
        final layout = ShelfLabelLayout.fromJson(
          Map<String, dynamic>.from(layoutRaw),
        );
        if (layout.elements.isEmpty || layout.sheet.perPage == 0) continue;
        final name = _str(item['name']).trim();
        profiles.add(
          ShelfLabelProfile(
            id: id,
            name: name.isEmpty ? 'ไม่มีชื่อ' : name,
            layout: layout,
          ),
        );
      }
    }
    if (profiles.isEmpty) return fallback;
    final active = _str(json['activeProfileId']);
    return ShelfLabelSettings(
      activeProfileId: profiles.any((p) => p.id == active)
          ? active
          : profiles.first.id,
      profiles: profiles,
    );
  }

  Map<String, dynamic> toJson() => {
    'activeProfileId': activeProfileId,
    'profiles': [for (final p in profiles) p.toJson()],
  };
}

class ShelfLabelPromo {
  const ShelfLabelPromo({
    required this.priceSatang,
    required this.group,
    required this.name,
    this.endsAt,
  });

  final int priceSatang;
  final String group;
  final String name;
  final DateTime? endsAt;
}

class ShelfLabelData {
  const ShelfLabelData({
    required this.name,
    required this.priceSatang,
    required this.printedAt,
    this.unit = '',
    this.barcode = '',
    this.sku = '',
    this.category = '',
    this.location = '',
    this.storeName = '',
    this.promo,
  });

  factory ShelfLabelData.sample({
    required String storeName,
    required String promoGroup,
  }) {
    final now = DateTime.now();
    return ShelfLabelData(
      name: 'น้ำดื่ม ตราคริสตัล 600 มล.',
      priceSatang: 1000,
      unit: 'ขวด',
      barcode: '8850123456789',
      sku: 'SKU-001',
      category: 'เครื่องดื่ม',
      location: 'A1 ชั้นวาง 1',
      storeName: storeName,
      printedAt: now,
      promo: ShelfLabelPromo(
        priceSatang: 800,
        group: promoGroup == 'best' ? 'farmer' : promoGroup,
        name: 'ราคาสมาชิก',
        endsAt: DateTime(now.year, 12, 31),
      ),
    );
  }

  final String name;
  final int priceSatang;
  final String unit;
  final String barcode;
  final String sku;
  final String category;
  final String location;
  final String storeName;
  final DateTime printedAt;
  final ShelfLabelPromo? promo;
}

String formatShelfPrice(int satang, {bool alwaysDecimals = false}) {
  final whole = (satang ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final cents = satang % 100;
  if (!alwaysDecimals && cents == 0) return whole;
  return '$whole.${cents.toString().padLeft(2, '0')}';
}

/// dd/MM/yy in the Buddhist era.
String formatShelfDate(DateTime date) {
  final d = date.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${two((d.year + 543) % 100)}';
}

final _printableAscii = RegExp(r'^[\x20-\x7e]+$');

/// Text to draw, or `null` when the element is hidden for this product.
String? resolveShelfLabelContent(
  ShelfLabelElement el,
  ShelfLabelLayout layout,
  ShelfLabelData data,
) {
  final promo = data.promo;
  if (el.visibility == ShelfLabelVisibility.promo && promo == null) {
    return null;
  }
  if (el.visibility == ShelfLabelVisibility.noPromo && promo != null) {
    return null;
  }
  String price(int s) =>
      formatShelfPrice(s, alwaysDecimals: layout.alwaysDecimals);
  final endsAt = promo?.endsAt;
  final value = switch (el.type) {
    ShelfLabelElementType.name => data.name,
    ShelfLabelElementType.price => price(data.priceSatang),
    ShelfLabelElementType.unit => data.unit,
    ShelfLabelElementType.sku => data.sku,
    ShelfLabelElementType.storeName =>
      el.text.trim().isNotEmpty ? el.text : data.storeName,
    ShelfLabelElementType.location => data.location,
    ShelfLabelElementType.category => data.category,
    ShelfLabelElementType.printDate => formatShelfDate(data.printedAt),
    ShelfLabelElementType.promoPrice =>
      promo == null ? '' : price(promo.priceSatang),
    ShelfLabelElementType.promoGroup =>
      promo == null ? '' : shelfLabelGroupLabels[promo.group] ?? '',
    ShelfLabelElementType.promoName => promo?.name ?? '',
    ShelfLabelElementType.promoSaving =>
      promo == null ? '' : price(data.priceSatang - promo.priceSatang),
    ShelfLabelElementType.promoEndsAt =>
      endsAt == null ? '' : formatShelfDate(endsAt),
    ShelfLabelElementType.text => el.text,
    ShelfLabelElementType.barcode =>
      data.barcode.trim().isNotEmpty ? data.barcode : data.sku,
    ShelfLabelElementType.box => '',
  }.trim();
  if (el.type == ShelfLabelElementType.box) return '';
  if (value.isEmpty) return null;
  if (el.type == ShelfLabelElementType.barcode) {
    return _printableAscii.hasMatch(value) ? value : null;
  }
  return '${el.prefix}$value${el.suffix}';
}
