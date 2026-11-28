import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'app.dart';
import 'models.dart';
import 'profile.dart';

String plural(int n, String one, String few, String many) {
  final a = n % 10, b = n % 100;
  if (a == 1 && b != 11) return one;
  if (a >= 2 && a <= 4 && (b < 12 || b > 14)) return few;
  return many;
}

String tracksLabel(int n) => '$n ${plural(n, 'трек', 'трека', 'треков')}';

String fmt(Duration d) {
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '${d.inMinutes}:$s';
}

/// Импорт аудиофайлов с компьютера в медиатеку.
Future<void> importFiles() async {
  final r = await FilePicker.platform
      .pickFiles(type: FileType.audio, allowMultiple: true);
  if (r == null) return;
  final tracks = <Track>[];
  for (final f in r.files) {
    final p = f.path;
    if (p == null) continue;
    final base = f.name.contains('.')
        ? f.name.substring(0, f.name.lastIndexOf('.'))
        : f.name;
    var artist = 'Локальный файл';
    var title = base;
    final i = base.indexOf(' - ');
    if (i > 0) {
      artist = base.substring(0, i).trim();
      title = base.substring(i + 3).trim();
    }
    tracks.add(Track(id: 'local:$p', title: title, artist: artist, uri: p));
  }
  store.addImported(tracks);
}

Future<String?> askName(BuildContext context,
    {String title = 'Название плейлиста', String initial = ''}) {
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kSurface,
      title: Text(title),
      content: TextField(
        controller: c,
        autofocus: true,
        onSubmitted: (v) => Navigator.pop(ctx, v.trim().isEmpty ? null : v.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        TextButton(
          onPressed: () =>
              Navigator.pop(ctx, c.text.trim().isEmpty ? null : c.text.trim()),
          child: const Text('Готово'),
        ),
      ],
    ),
  );
}

Future<void> createPlaylistFlow(BuildContext context) async {
  final n = await askName(context);
  if (n != null) store.createPlaylist(n);
}

Future<void> pickPlaylist(BuildContext context, Track t) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: kSurface,
    builder: (ctx) => SafeArea(
      child: ListenableBuilder(
        listenable: store,
        builder: (_, __) => ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Новый плейлист'),
              onTap: () => createPlaylistFlow(ctx),
            ),
            for (final p in store.playlists)
              ListTile(
                leading: const Icon(Icons.queue_music_rounded),
                title: Text(p.name),
                subtitle: Text(tracksLabel(p.tracks.length)),
                onTap: () {
                  store.addToPlaylist(p, t);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    ),
  );
}

class Avatar extends StatelessWidget {
  final double size;
  const Avatar({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final p = store.avatarPath;
        final has = p != null && File(p).existsSync();
        return CircleAvatar(
          radius: size / 2,
          backgroundColor: const Color(0xFF2A2A2D),
          backgroundImage: has ? FileImage(File(p!)) : null,
          child: has
              ? null
              : Text(
                  store.name.isEmpty ? '?' : store.name[0].toUpperCase(),
                  style: TextStyle(fontSize: size * 0.4, fontWeight: FontWeight.w700),
                ),
        );
      },
    );
  }
}

class PageHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const PageHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      child: Row(
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ProfilePage())),
              child: const Avatar(size: 48),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: title == 'LANE' ? 2.0 : 0.0,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  const SectionTitle(this.title, {super.key, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(subtitle!,
                  style: const TextStyle(fontSize: 16, color: Colors.white60)),
            ),
        ],
      ),
    );
  }
}

class Cover extends StatelessWidget {
  final Track? track;
  final double size;
  final double radius;
  const Cover({super.key, this.track, this.size = 56, this.radius = 10});

  @override
  Widget build(BuildContext context) {
    final t = track;
    final hue = t == null ? 30.0 : (t.id.hashCode.abs() % 360).toDouble();
    final c = HSLColor.fromAHSL(1, hue, 0.45, 0.28).toColor();
    final ph = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c, kBg],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(Icons.music_note_rounded, color: Colors.white54, size: size * 0.4),
    );
    final url = t?.cover;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: url == null
            ? ph
            : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => ph),
      ),
    );
  }
}

class TrackCard extends StatelessWidget {
  final Track track;
  final List<Track> queue;
  final int index;
  final double size;
  const TrackCard({
    super.key,
    required this.track,
    required this.queue,
    required this.index,
    this.size = 180,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => player.playQueue(queue, index),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Cover(track: track, size: size, radius: 20),
            const SizedBox(height: 10),
            Text(track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            Text(track.artist,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, color: Colors.white60)),
          ],
        ),
      ),
    );
  }
}

class TrackMenu extends StatelessWidget {
  final Track track;
  const TrackMenu(this.track, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => PopupMenuButton<String>(
        icon: const Icon(Icons.more_horiz, color: Colors.white54),
        color: const Color(0xFF242426),
        onSelected: (v) {
          if (v == 'like') {
            store.toggleLike(track);
          } else if (v == 'pl') {
            pickPlaylist(context, track);
          } else if (v == 'rm') {
            store.removeImported(track);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
              value: 'like',
              child: Text(store.isLiked(track) ? 'Убрать из любимых' : 'В любимые')),
          const PopupMenuItem(value: 'pl', child: Text('Добавить в плейлист')),
          if (store.imported.any((e) => e.id == track.id))
            const PopupMenuItem(value: 'rm', child: Text('Удалить из медиатеки')),
        ],
      ),
    );
  }
}

class TrackTile extends StatelessWidget {
  final Track track;
  final List<Track> queue;
  final int index;
  final int? rank;
  final VoidCallback? onTap;
  final Widget? trailing;
  const TrackTile({
    super.key,
    required this.track,
    required this.queue,
    required this.index,
    this.rank,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final isCurrent = player.current?.id == track.id;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
          onTap: onTap ?? () => player.playQueue(queue, index),
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (rank != null)
                SizedBox(
                  width: 32,
                  child: Text('$rank',
                      style: const TextStyle(fontSize: 18, color: Colors.white70)),
                ),
              Cover(track: track, size: 52),
            ],
          ),
          title: Text(track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: isCurrent ? kCoral : Colors.white)),
          subtitle: Text(track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white60)),
          trailing: trailing ?? TrackMenu(track),
        );
      },
    );
  }
}

class BigCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  const BigCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.iconColor = kGold,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          height: 140,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF181818),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(subtitle,
                        style: const TextStyle(fontSize: 17, color: Colors.white60)),
                  ],
                ),
              ),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3A2A12), Color(0xFF0C0C0C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: iconColor, size: 44),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TrackListPage extends StatelessWidget {
  final String title;
  final List<Track> Function() source;
  const TrackListPage({super.key, required this.title, required this.source});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: Text(title), backgroundColor: kBg),
      body: ListenableBuilder(
        listenable: store,
        builder: (_, __) {
          final ts = source();
          if (ts.isEmpty) {
            return const Center(
                child: Text('Пока пусто', style: TextStyle(color: Colors.white54)));
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: () => player.playQueue(ts, 0),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Слушать'),
                  ),
                ),
              ),
              for (var i = 0; i < ts.length; i++)
                TrackTile(track: ts[i], queue: ts, index: i),
            ],
          );
        },
      ),
    );
  }
}
