enum WeatherCondition {
  sunny,
  partlyCloudy,
  cloudy,
  fog,
  rain,
  storm,
  snow,
}

/// Where the wind blows from.
enum WindDirection {
  n,
  ne,
  e,
  se,
  s,
  sw,
  w,
  nw,
}

/// The weather at a session, as far as the coach noted it.
class Weather {
  final WeatherCondition? condition;
  final int? tempC;
  final double? windMs;
  final WindDirection? windDir;

  const Weather({
    this.condition,
    this.tempC,
    this.windMs,
    this.windDir,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      condition: switch (json['condition']) {
        final String name => WeatherCondition.values.byName(name),
        _ => null,
      },
      tempC: json['tempC'] as int?,
      windMs: (json['windMs'] as num?)?.toDouble(),
      windDir: switch (json['windDir']) {
        final String name => WindDirection.values.byName(name),
        _ => null,
      },
    );
  }

  bool get isEmpty =>
      condition == null && tempC == null && windMs == null && windDir == null;

  Map<String, dynamic> toJson() => {
    'condition': condition?.name,
    'tempC': tempC,
    'windMs': windMs,
    'windDir': windDir?.name,
  };
}
