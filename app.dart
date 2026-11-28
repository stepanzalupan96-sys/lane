import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'player.dart';
import 'repository.dart';
import 'store.dart';

const kBg = Color(0xFF121212);
const kSurface = Color(0xFF1C1C1E);
const kCoral = Color(0xFFFF7B7B);
const kGold = Color(0xFFE8A33D);

final LibraryStore store = LibraryStore();
final PlayerController player = PlayerController();
final MusicRepository repo = DemoRepository(store);

/// Позволяет листать горизонтальные списки мышью.
class AppScroll extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}
