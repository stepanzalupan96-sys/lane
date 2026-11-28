import 'package:flutter/material.dart';
import 'app.dart';
import 'models.dart';
import 'widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<List<Track>> _popular = repo.popular();
  late final Future<List<Track>> _discover = repo.discover();

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'Доброй ночи';
    if (h < 12) return 'Доброе утро';
    if (h < 18) return 'Добрый день';
    return 'Добрый вечер';
  }

  Widget _hList(List<Track> ts) => SizedBox(
        height: 290,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          scrollDirection: Axis.horizontal,
          itemCount: ts.length,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (_, i) => TrackCard(track: ts[i], queue: ts, index: i),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final night = DateTime.now().hour >= 18 || DateTime.now().hour < 5;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            PageHeader(
              title: 'LANE',
              trailing: IconButton(
                iconSize: 30,
                icon: const Icon(Icons.notifications_none_rounded),
                onPressed: () => ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Новых уведомлений нет'))),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
              child: Text(_greeting(),
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(store.name,
                  style: const TextStyle(fontSize: 22, color: Colors.white70)),
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<Track>>(
              future: _popular,
              builder: (context, snap) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      final ts = [...store.imported, ...(snap.data ?? <Track>[])];
                      if (ts.isNotEmpty) player.playQueue(ts, 0);
                    },
                    child: SizedBox(
                      width: 220,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 220,
                            height: 220,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: night
                                    ? const [Color(0xFF7A4A12), Color(0xFF2A1A08)]
                                    : const [Color(0xFF8A6A2A), Color(0xFF2E2410)],
                              ),
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: Icon(
                                    night ? Icons.nights_stay_rounded : Icons.wb_sunny_rounded,
                                    size: 90,
                                    color: const Color(0xFFFFD27A),
                                  ),
                                ),
                                const Positioned(
                                  right: 14,
                                  bottom: 10,
                                  child: Text('LANE',
                                      style: TextStyle(
                                          color: kGold,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text('${_greeting()} Mix',
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w600)),
                          Text('Подобрано специально для ${store.name}',
                              style: const TextStyle(fontSize: 16, color: Colors.white60)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SectionTitle('Недавно прослушано'),
            if (store.recent.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text('Здесь появятся треки, которые вы слушали',
                    style: TextStyle(color: Colors.white54)),
              )
            else
              _hList(store.recent),
            const SectionTitle('Популярное'),
            FutureBuilder<List<Track>>(
              future: _popular,
              builder: (context, snap) {
                final ts = snap.data ?? <Track>[];
                return Column(
                  children: [
                    for (var i = 0; i < ts.length; i++)
                      TrackTile(track: ts[i], queue: ts, index: i, rank: i + 1),
                  ],
                );
              },
            ),
            const SectionTitle('Открытия', subtitle: 'На основе ваших вкусов'),
            FutureBuilder<List<Track>>(
              future: _discover,
              builder: (context, snap) =>
                  snap.hasData ? _hList(snap.data!) : const SizedBox(height: 290),
            ),
          ],
        ),
      ),
    );
  }
}
