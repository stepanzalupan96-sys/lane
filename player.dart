import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart' hide Track;
import 'models.dart';

class PlayerController extends ChangeNotifier {
  final Player _p = Player();
  List<Track> queue = const [];
  int index = -1;
  bool playing = false;
  String? error;
  void Function(Track)? onStart;

  final ValueNotifier<Duration> position = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> duration = ValueNotifier(Duration.zero);

  Track? get current =>
      (index >= 0 && index < queue.length) ? queue[index] : null;

  PlayerController() {
    _p.stream.playing.listen((v) {
      playing = v;
      notifyListeners();
    });
    _p.stream.position.listen((v) => position.value = v);
    _p.stream.duration.listen((v) => duration.value = v);
    _p.stream.completed.listen((c) {
      if (c) next();
    });
  }

  Future<void> playQueue(List<Track> tracks, int i) async {
    queue = List.of(tracks);
    index = i;
    await _open();
  }

  Future<void> _open() async {
    final t = current;
    if (t == null) return;
    error = null;
    position.value = Duration.zero;
    duration.value = Duration.zero;
    if (t.uri == null) {
      error = 'У этого трека нет источника звука';
      await _p.stop();
      notifyListeners();
      return;
    }
    onStart?.call(t);
    notifyListeners();
    await _p.open(Media(t.uri!));
  }

  Future<void> toggle() async {
    if (current == null || current!.uri == null) return;
    await _p.playOrPause();
  }

  Future<void> next() async {
    if (index + 1 < queue.length) {
      index++;
      await _open();
    } else {
      await _p.pause();
    }
  }

  Future<void> prev() async {
    if (position.value.inSeconds > 3 || index <= 0) {
      await _p.seek(Duration.zero);
    } else {
      index--;
      await _open();
    }
  }

  Future<void> seek(Duration d) => _p.seek(d);
}
