// ignore_for_file: constant_identifier_names

enum DurationFormatType {
  s,
  ms,
  hm,
  hms,
  unpaddedHm,
  unpaddedHms,
}

extension DurationExtension on Duration {
  String format(DurationFormatType format) {
    String hours = inHours.toString();
    String minutes = inMinutes.remainder(60).toString();
    String seconds = inSeconds.remainder(60).toString();

    return switch (format) {
      .s => '$seconds"',
      .ms => '${minutes.padLeft(2, '0')}:${seconds.padLeft(2, '0')}',
      .hm => '${hours.padLeft(2, '0')}:${minutes.padLeft(2, '0')}',
      .hms =>
        '${hours.padLeft(2, '0')}:${minutes.padLeft(2, '0')}:${seconds.padLeft(2, '0')}',
      .unpaddedHm => '$hours:$minutes',
      .unpaddedHms => '$hours:$minutes:$seconds',
    };
  }

  /// As a stopwatch shows it, such as `4:05.37`, cut to [decimals] digits.
  String toStopwatchString({int decimals = 2}) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    final seconds = twoDigits(inSeconds.remainder(60));
    final time = inHours == 0
        ? '$inMinutes:$seconds'
        : '$inHours:${twoDigits(inMinutes.remainder(60))}:$seconds';
    if (decimals == 0) return time;
    final fraction = inMilliseconds.remainder(1000).toString().padLeft(3, '0');
    return '$time.${fraction.substring(0, decimals)}';
  }

  String formatSecondsOrMs() {
    if (inSeconds >= 60) {
      return format(.ms);
    }
    return format(.s);
  }
}
