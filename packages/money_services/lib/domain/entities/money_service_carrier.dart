class MoneyServiceCarrier {
  const MoneyServiceCarrier({
    required this.id,
    required this.name,
    required this.enabled,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final bool enabled;
  final int sortOrder;

  static const defaults = <MoneyServiceCarrier>[
    MoneyServiceCarrier(id: 'ais', name: 'AIS', enabled: true, sortOrder: 0),
    MoneyServiceCarrier(id: 'dtac', name: 'DTAC', enabled: true, sortOrder: 1),
    MoneyServiceCarrier(
      id: 'true',
      name: 'TrueMove H',
      enabled: true,
      sortOrder: 2,
    ),
  ];
}