import 'models.dart';
import 'store.dart';

/// Источник каталога музыки.
///
/// Сейчас используется DemoRepository: демо-треки (без звука) + ваши
/// импортированные файлы. Чтобы подключить настоящий каталог, напишите
/// свой класс, который реализует MusicRepository и ходит на ваш сервер
/// (например, через пакет http), и подставьте его в app.dart.
abstract class MusicRepository {
  Future<List<Track>> search(String query);
  Future<List<Track>> popular();
  Future<List<Track>> discover();
}

class DemoRepository implements MusicRepository {
  final LibraryStore store;
  DemoRepository(this.store);

  // У демо-треков нет uri, поэтому они не воспроизводятся: это заглушки для интерфейса.
  final List<Track> _demo = List.generate(
    12,
    (i) => Track(
      id: 'demo$i',
      title: 'Демо-трек ${i + 1}',
      artist: 'Исполнитель ${(i % 4) + 1}',
    ),
  );

  @override
  Future<List<Track>> popular() async => _demo.take(5).toList();

  @override
  Future<List<Track>> discover() async => _demo.skip(5).toList();

  @override
  Future<List<Track>> search(String query) async {
    final q = query.toLowerCase();
    return [...store.imported, ..._demo]
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            t.artist.toLowerCase().contains(q))
        .toList();
  }
}
