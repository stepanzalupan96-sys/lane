class Track {
  final String id;
  final String title;
  final String artist;
  final String? uri; // путь к файлу или http-ссылка на аудио
  final String? cover; // http-ссылка на обложку

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    this.uri,
    this.cover,
  });

  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'artist': artist, 'uri': uri, 'cover': cover};

  factory Track.fromJson(Map<String, dynamic> j) => Track(
        id: j['id'] as String,
        title: j['title'] as String,
        artist: j['artist'] as String,
        uri: j['uri'] as String?,
        cover: j['cover'] as String?,
      );
}

class Playlist {
  String name;
  List<Track> tracks;
  Playlist(this.name, [List<Track>? tracks]) : tracks = tracks ?? [];

  Map<String, dynamic> toJson() =>
      {'name': name, 'tracks': tracks.map((e) => e.toJson()).toList()};

  factory Playlist.fromJson(Map<String, dynamic> j) => Playlist(
        j['name'] as String,
        (j['tracks'] as List)
            .map((e) => Track.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
