import 'package:evostream/services/sound_service.dart';

class SilentSounds implements SoundService {
  final played = <String>[];

  @override
  Future<void> beep() async => played.add('beep');

  @override
  Future<void> startBeep() async => played.add('start');

  @override
  Future<void> goBeep() async => played.add('go');

  @override
  Future<void> endBeep() async => played.add('end');

  @override
  Future<void> finishBeep() async => played.add('finish');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
