import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/session/weather.dart';
import 'package:flutter/material.dart';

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
