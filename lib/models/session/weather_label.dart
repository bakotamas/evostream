import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/session/weather.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension WeatherLabel on Weather {
  /// All that was noted, in one line.
  String label(AppLocalizations l10n) {
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final wind = [
      if (windMs case final windMs?) '${number.format(windMs)} m/s',
      ?windDir?.label(l10n).toLowerCase(),
    ];
    return [
      ?condition?.label(l10n),
      if (tempC != null) '$tempC °C',
      if (wind.isNotEmpty) '${l10n.wind}: ${wind.join(', ')}',
    ].join(' · ');
  }
}

extension WeatherConditionLabel on WeatherCondition {
  String label(AppLocalizations l10n) => switch (this) {
    .sunny => l10n.sunny,
    .partlyCloudy => l10n.partlyCloudy,
    .cloudy => l10n.cloudy,
    .fog => l10n.fog,
    .rain => l10n.rain,
    .storm => l10n.storm,
    .snow => l10n.snow,
  };

  IconData get icon => switch (this) {
    .sunny => Icons.sunny,
    .partlyCloudy => Icons.wb_cloudy_outlined,
    .cloudy => Icons.cloud,
    .fog => Icons.foggy,
    .rain => Icons.water_drop,
    .storm => Icons.thunderstorm,
    .snow => Icons.ac_unit,
  };
}

extension WindDirectionLabel on WindDirection {
  String label(AppLocalizations l10n) => switch (this) {
    .n => l10n.north,
    .ne => l10n.northEast,
    .e => l10n.east,
    .se => l10n.southEast,
    .s => l10n.south,
    .sw => l10n.southWest,
    .w => l10n.west,
    .nw => l10n.northWest,
  };
}
