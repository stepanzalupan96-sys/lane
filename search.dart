import 'dart:async';
import 'package:flutter/material.dart';
import 'app.dart';
import 'models.dart';
import 'widgets.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _q = '';
  Future<List<Track>>? _res;
  Timer? _debounce;

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _q = v.trim();
        _res = _q.isEmpty ? null : repo.search(_q);
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _play(Track t) {
    store.addRecentSearch(t);
    player.playQueue([t], 0);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const PageHeader(title: 'Поиск'),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: TextField(
              onChanged: _onChanged,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                hintText: 'Поиск людей, треков и альбомов',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search_rounded, size: 28),
                filled: true,
                fillColor: kSurface,
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _q.isEmpty
                ? ListenableBuilder(
                    listenable: store,
                    builder: (context, _) => ListView(
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
                          child: Text('Недавно искали',
                              style: TextStyle(fontSize: 22, color: Colors.white70)),
                        ),
                        if (store.recentSearches.isEmpty)
                          const Padding(
                            padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
                            child: Text('Пока пусто',
                                style: TextStyle(color: Colors.white54)),
                          ),
                        for (final t in store.recentSearches)
                          TrackTile(
                            track: t,
                            queue: [t],
                            index: 0,
                            onTap: () => _play(t),
                            trailing: IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => store.removeRecentSearch(t),
                            ),
                          ),
                      ],
                    ),
                  )
                : FutureBuilder<List<Track>>(
                    future: _res,
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final ts = snap.data!;
                      if (ts.isEmpty) {
                        return const Center(
                            child: Text('Ничего не найдено',
                                style: TextStyle(color: Colors.white54)));
                      }
                      return ListView(
                        children: [
                          for (var i = 0; i < ts.length; i++)
                            TrackTile(
                              track: ts[i],
                              queue: ts,
                              index: i,
                              onTap: () {
                                store.addRecentSearch(ts[i]);
                                player.playQueue(ts, i);
                              },
                            ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
