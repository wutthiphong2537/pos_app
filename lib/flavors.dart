enum Flavor {
  dev,
  stg,
  prd,
}

class F {
  static Flavor? appFlavor;

  static String get name => appFlavor?.name ?? '';

  static String get title {
    switch (appFlavor) {
      case Flavor.dev:
        return 'POS Dev';
      case Flavor.stg:
        return 'POS Stg';
      case Flavor.prd:
        return 'POS';
      default:
        return 'POS';
    }
  }
}
