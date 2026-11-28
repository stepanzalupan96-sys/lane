import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

/// Локальное хранилище: профиль, любимые треки, плейлисты, история.
class LibraryStore extends ChangeNotifier {
  String name = 'zxone';
  String handle = 'xwzxw1';
  String bio = 'некоронованный король';
  String? avatarPath;
  List<Track> liked = [];
  List<Track> imported = [];
  List<Track> recent = [];
  List<Track> recentSearches = [];
  List<Playlist> playlists = [];

  bool isLiked(Track t) => liked.any((e) => e.id == t.id);

  List<Track> _tracks(dynamic l) => ((l as List?) ?? [])
      .map((e) => Track.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('lane_state');
    if (raw == null) return;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      name = m['name'] as String? ?? name;
      handle = m['handle'] as String? ?? handle;
      bio = m['bio'] as String? ?? bio;
      avatarPath = m['avatarPath'] as String?;
      liked = _tracks(m['liked']);
      imported = _tracks(m['imported']);
      recent = _tracks(m['recent']);
      recentSearches = _tracks(m['recentSearches']);
      playlists = ((m['playlists'] as List?) ?? [])
          .map((e) => Playlist.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {}
  }

  Future<void> _save() async {
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      'lane_state',
      jsonEncode({
        'name': name,
        'handle': handle,
        'bio': bio,
        'avatarPath': avatarPath,
        'liked': liked.map((e) => e.toJson()).toList(),
        'imported': imported.map((e) => e.toJson()).toList(),
        'recent': recent.map((e) => e.toJson()).toList(),
        'recentSearches': recentSearches.map((e) => e.toJson()).toList(),
        'playlists': playlists.map((e) => e.toJson()).toList(),
      }),
    );
  }

  void toggleLike(Track t) {
    if (isLiked(t)) {
      liked.removeWhere((e) => e.id == t.id);
    } else {
      liked.insert(0, t);
    }
    _save();
  }

  void addImported(List<Track> ts) {
    for (final t in ts) {
      if (!imported.any((e) => e.id == t.id)) imported.add(t);
    }
    _save();
  }

  void removeImported(Track t) {
    imported.removeWhere((e) => e.id == t.id);
    _save();
  }

  void addRecent(Track t) {
    recent.removeWhere((e) => e.id == t.id);
    recent.insert(0, t);
    if (recent.length > 20) recent = recent.sublist(0, 20);
    _save();
  }

  void addRecentSearch(Track t) {
    recentSearches.removeWhere((e) => e.id == t.id);
    recentSearches.insert(0, t);
    if (recentSearches.length > 15) recentSearches = recentSearches.sublist(0, 15);
    _save();
  }

  void removeRecentSearch(Track t) {
    recentSearches.removeWhere((e) => e.id == t.id);
    _save();
  }

  void createPlaylist(String n) {
    playlists.add(Playlist(n));
    _save();
  }

  void addToPlaylist(Playlist p, Track t) {
    if (!p.tracks.any((e) => e.id == t.id)) p.tracks.add(t);
    _save();
  }

  void updateProfile({String? name, String? handle, String? bio, String? avatar}) {
    if (name != null) this.name = name;
    if (handle != null) this.handle = handle;
    if (bio != null) this.bio = bio;
    if (avatar != null) avatarPath = avatar;
    _save();
  }
}
