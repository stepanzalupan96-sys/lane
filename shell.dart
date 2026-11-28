import 'package:flutter/material.dart';
import 'app.dart';
import 'home.dart';
import 'library.dart';
import 'search.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  static const _pages = <Widget>[HomePage(), SearchPage(), LibraryPage()];
  static const _off = [Icons.home_outlined, Icons.search_rounded, Icons.menu_rounded];
  static const _on = [Icons.home_rounded, Icons.search_rounded, Icons.menu_rounded];
  static const _labels = ['Главная', 'Поиск', 'Медиатека'];

  Widget _btn(int i) => IconButton(
        tooltip: _labels[i],
        iconSize: 32,
        color: _tab == i ? Colors.white : Colors.white54,
        icon: Icon(_tab == i ? _on[i] : _off[i]),
        onPressed: () => setState(() => _tab = i),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: LayoutBuilder(
        builder: (context, c) {
          final stack = IndexedStack(index: _tab, children: _pages);
          if (c.maxWidth >= 800) {
            final w = (c.maxWidth - 88).clamp(0.0, 1100.0).toDouble();
            return Row(
              children: [
                Container(
                  width: 88,
                  color: const Color(0xFF0E0E0E),
                  child: Column(
                    children: [
                      const SizedBox(height: 28),
                      const Text('LANE',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                      const SizedBox(height: 28),
                      for (var i = 0; i < 3; i++)
                        Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: _btn(i)),
                    ],
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(width: w, child: stack),
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: stack),
              Container(
                height: 76,
                decoration: const BoxDecoration(
                  color: Color(0xFF161618),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [for (var i = 0; i < 3; i++) _btn(i)],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
