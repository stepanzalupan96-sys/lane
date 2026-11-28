import 'package:flutter/material.dart';
import 'app.dart';
import 'models.dart';
import 'widgets.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  int _f = 0;

  Widget _chip(String t, int i) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: ChoiceChip(
          label: Text(t),
          selected: _f == i,
          onSelected: (_) => setState(() => _f = i),
          showCheckmark: false,
          selectedColor: Colors.white,
          backgroundColor: kSurface,
          side: BorderSide.none,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          labelStyle:
              TextStyle(fontSize: 16, color: _f == i ? Colors.black : Colors.white),
        ),
      );

  List<Track> get _allTracks {
    final seen = <String>{};
    return [...store.imported, ...store.liked, ...store.recent]
        .where((t) => seen.add(t.id))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final likedCard = BigCard(
            title: 'Любимые треки',
            subtitle: tracksLabel(store.liked.length),
            icon: Icons.favorite_rounded,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) =>
                  TrackListPage(title: 'Любимые треки', source: () => store.liked),
            )),
          );
          final playlistCards = [
            for (final p in store.playlists)
              BigCard(
                title: p.name,
                subtitle: tracksLabel(p.tracks.length),
                icon: Icons.queue_music_rounded,
                iconColor: kCoral,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => TrackListPage(title: p.name, source: () => p.tracks),
                )),
              ),
          ];
          final artists = _allTracks.map((t) => t.artist).toSet().toList()..sort();

          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              PageHeader(
                title: 'Медиатека',
                trailing: PopupMenuButton<String>(
                  icon: const Icon(Icons.add_rounded, size: 36),
                  color: const Color(0xFF242426),
                  onSelected: (v) {
                    if (v == 'import') importFiles();
                    if (v == 'pl') createPlaylistFlow(context);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'import', child: Text('Импортировать треки')),
                    PopupMenuItem(value: 'pl', child: Text('Создать плейлист')),
                  ],
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Row(children: [
                  _chip('Все', 0),
                  _chip('Плейлисты', 1),
                  _chip('Исполнители', 2),
                  _chip('Альбомы', 3),
                ]),
              ),
              if (_f == 0) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: importFiles,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white24),
                        color: const Color(0xFF161212),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('Импортировать треки',
                                    style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: kCoral)),
                                SizedBox(height: 8),
                                Text('Добавьте музыку с вашего компьютера в Lane',
                                    style:
                                        TextStyle(fontSize: 16, color: Colors.white60)),
                              ],
                            ),
                          ),
                          const Icon(Icons.audio_file_rounded, color: kCoral, size: 44),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              if (_f == 0 || _f == 1) ...[likedCard, ...playlistCards],
              if (_f == 0 && store.imported.isNotEmpty) ...[
                const SectionTitle('Мои файлы'),
                for (var i = 0; i < store.imported.length; i++)
                  TrackTile(track: store.imported[i], queue: store.imported, index: i),
              ],
              if (_f == 2)
                if (artists.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Исполнители появятся здесь',
                        style: TextStyle(color: Colors.white54)),
                  )
                else
                  for (final a in artists)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor: const Color(0xFF2A2A2D),
                        child: Text(a.isEmpty ? '?' : a[0].toUpperCase()),
                      ),
                      title: Text(a, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text('Исполнитель'),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => TrackListPage(
                          title: a,
                          source: () => _allTracks.where((t) => t.artist == a).toList(),
                        ),
                      )),
                    ),
              if (_f == 3)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Альбомы появятся, когда в каталоге будут данные об альбомах',
                      style: TextStyle(color: Colors.white54)),
                ),
            ],
          );
        },
      ),
    );
  }
}
