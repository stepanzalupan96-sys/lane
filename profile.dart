import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'app.dart';
import 'widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _edit(BuildContext context) async {
    final n = TextEditingController(text: store.name);
    final h = TextEditingController(text: store.handle);
    final b = TextEditingController(text: store.bio);
    String? avatar;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: kSurface,
          title: const Text('Редактировать профиль'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: n, decoration: const InputDecoration(labelText: 'Имя')),
                TextField(
                    controller: h,
                    decoration: const InputDecoration(labelText: 'Ник', prefixText: '@')),
                TextField(
                    controller: b, decoration: const InputDecoration(labelText: 'О себе')),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  icon: const Icon(Icons.image_outlined),
                  label: Text(avatar == null ? 'Выбрать аватар' : 'Аватар выбран'),
                  onPressed: () async {
                    final r = await FilePicker.platform.pickFiles(type: FileType.image);
                    if (r != null && r.files.single.path != null) {
                      setS(() => avatar = r.files.single.path);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
            TextButton(
              onPressed: () {
                store.updateProfile(
                    name: n.text.trim(), handle: h.text.trim(), bio: b.text.trim(), avatar: avatar);
                Navigator.pop(ctx);
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [Color(0xFF1E2422), kBg],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton.filledTonal(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    IconButton.filledTonal(
                      onPressed: () => showAboutDialog(
                        context: context,
                        applicationName: 'Lane',
                        applicationVersion: '1.0.0 для Windows',
                      ),
                      icon: const Icon(Icons.settings_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                Align(alignment: Alignment.centerLeft, child: Avatar(size: 120)),
                const SizedBox(height: 24),
                Text(store.name,
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('@${store.handle}',
                    style: const TextStyle(fontSize: 20, color: Colors.white54)),
                const SizedBox(height: 12),
                Text(store.bio,
                    style: const TextStyle(fontSize: 20, color: Colors.white70)),
                const SizedBox(height: 24),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.white, foregroundColor: Colors.black),
                    onPressed: () => _edit(context),
                    child: const Text('Редактировать профиль',
                        style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 24),
                const Row(
                  children: [
                    Text('0 подписчиков', style: TextStyle(fontSize: 20)),
                    SizedBox(width: 32),
                    Text('0 подписок', style: TextStyle(fontSize: 20)),
                  ],
                ),
                const SizedBox(height: 32),
                Wrap(
                  spacing: 16,
                  runSpacing: 24,
                  children: [
                    _tile(
                      context,
                      label: 'Создать',
                      sub: 'плейлист',
                      icon: Icons.add_rounded,
                      onTap: () => createPlaylistFlow(context),
                    ),
                    for (final p in store.playlists)
                      _tile(
                        context,
                        label: p.name,
                        sub: tracksLabel(p.tracks.length),
                        icon: Icons.queue_music_rounded,
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) =>
                              TrackListPage(title: p.name, source: () => p.tracks),
                        )),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context,
      {required String label,
      required String sub,
      required IconData icon,
      required VoidCallback onTap}) {
    return SizedBox(
      width: 190,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 190,
              height: 190,
              alignment: Alignment.bottomLeft,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white12),
                gradient: const LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  colors: [Color(0xFF2A2A2D), Color(0xFF050505)],
                ),
              ),
              child: Icon(icon, size: 40),
            ),
            const SizedBox(height: 10),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
