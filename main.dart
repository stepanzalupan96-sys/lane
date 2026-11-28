import 'dart:async';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'app.dart';
import 'miniplayer.dart';
import 'shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await store.load();
  player.onStart = store.addRecent;
  runApp(const LaneApp());
}

class LaneApp extends StatelessWidget {
  const LaneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lane',
      debugShowCheckedModeBanner: false,
      scrollBehavior: AppScroll(),
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        colorScheme: const ColorScheme.dark(primary: kCoral, surface: kBg),
      ),
      // Мини-плеер живёт над всеми экранами, чтобы музыка управлялась отовсюду.
      builder: (context, child) => Column(
        children: [
          Expanded(child: child ?? const SizedBox.shrink()),
          const MiniPlayer(),
        ],
      ),
      home: const SplashGate(),
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});
  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  bool _done = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  Widget _blob(double angle, Alignment a) => Align(
        alignment: a,
        child: Transform.rotate(
          angle: angle,
          child: Container(
            width: 90,
            height: 150,
            decoration: BoxDecoration(
              border: Border.all(color: kCoral, width: 5),
              borderRadius: const BorderRadius.all(Radius.elliptical(45, 75)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: _done
          ? const Shell(key: ValueKey('shell'))
          : Scaffold(
              key: const ValueKey('splash'),
              backgroundColor: kBg,
              body: Center(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, __) => Transform.rotate(
                    angle: _c.value * 6.2831853,
                    child: SizedBox(
                      width: 300,
                      height: 300,
                      child: Stack(
                        children: [
                          _blob(-0.75, const Alignment(0.6, -0.6)),
                          _blob(-0.75, const Alignment(-0.6, 0.6)),
                          Center(
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: kCoral, width: 5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
