class Plant {
  const Plant({
    required this.id,
    required this.name,
    required this.outdoor,
    required this.intervalDays,
    required this.lastWatered,
  });

  /// Vazio enquanto a planta ainda não foi criada no servidor.
  final String id;
  final String name;
  final bool outdoor;
  final int intervalDays;
  final DateTime lastWatered;

  DateTime get nextWatering => DateTime(
    lastWatered.year,
    lastWatered.month,
    lastWatered.day + intervalDays,
  );

  bool needsWater(DateTime now) => !now.isBefore(nextWatering);

  Plant copyWith({DateTime? lastWatered}) => Plant(
    id: id,
    name: name,
    outdoor: outdoor,
    intervalDays: intervalDays,
    lastWatered: lastWatered ?? this.lastWatered,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'outdoor': outdoor,
    'intervalDays': intervalDays,
    'lastWatered': lastWatered.toIso8601String(),
  };

  factory Plant.fromJson(Map<String, dynamic> json) => Plant(
    id: json['id'] as String,
    name: json['name'] as String,
    outdoor: json['outdoor'] as bool,
    intervalDays: json['intervalDays'] as int,
    lastWatered: DateTime.parse(json['lastWatered'] as String),
  );
}
