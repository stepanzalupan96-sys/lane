import 'package:flutter/material.dart';
import 'app.dart';
import 'widgets.dart';

/// Плеер внизу окна: обложка, название, управление и перемотка.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([player, store]),
      builder: (context, _) {
        final t = player.current;
        if (t == null) return const SizedBox.shrink();
        final liked = store.isLiked(t);
        return Material(
          color: kSurface,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Cover(track: t, size: 44, radius: 8),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(t.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text(player.error ?? t.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 13,
                                    color: player.error != null ? kCoral : Colors.white60)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => store.toggleLike(t),
                        icon: Icon(
                          liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: liked ? kGold : Colors.white70,
                        ),
                      ),
                      IconButton(
                          onPressed: player.prev,
                          icon: const Icon(Icons.skip_previous_rounded)),
                      IconButton.filled(
                        onPressed: player.toggle,
                        style: IconButton.styleFrom(
                            backgroundColor: Colors.white, foregroundColor: Colors.black),
                        icon: Icon(player.playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded),
                      ),
                      IconButton(
                          onPressed: player.next,
                          icon: const Icon(Icons.skip_next_rounded)),
                    ],
                  ),
                  ValueListenableBuilder<Duration>(
                    valueListenable: player.duration,
                    builder: (_, d, __) => ValueListenableBuilder<Duration>(
                      valueListenable: player.position,
                      builder: (_, p, __) {
                        final max = d.inMilliseconds.toDouble();
                        final ok = max > 0;
                        final val =
                            ok ? p.inMilliseconds.toDouble().clamp(0.0, max).toDouble() : 0.0;
                        return Row(
                          children: [
                            Text(fmt(p),
                                style: const TextStyle(fontSize: 12, color: Colors.white60)),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 3,
                                  thumbShape:
                                      const RoundSliderThumbShape(enabledThumbRadius: 6),
                                  activeTrackColor: kCoral,
                                  thumbColor: kCoral,
                                ),
                                child: Slider(
                                  min: 0,
                                  max: ok ? max : 1,
                                  value: val,
                                  onChanged: ok
                                      ? (v) => player.seek(Duration(milliseconds: v.toInt()))
                                      : null,
                                ),
                              ),
                            ),
                            Text(fmt(d),
                                style: const TextStyle(fontSize: 12, color: Colors.white60)),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
