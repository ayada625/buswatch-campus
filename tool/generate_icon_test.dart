// Génère les images de l'icône à partir du logo dessiné en code (BusMark).
//
//   flutter test tool/generate_icon_test.dart
//   dart run flutter_launcher_icons
//
// Ce fichier n'est pas dans test/ : `flutter test` seul ne l'exécute pas.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:buswatch_campus/widgets/bus_mark.dart';

const _size = 1024.0;

const _background = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5AA2FF), Color(0xFF2F7BFF), Color(0xFF0B2A86)],
  ),
);

Future<void> _render(WidgetTester tester, String path, Widget child) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(key: key, child: child),
    ),
  );
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(path)..createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  testWidgets('génère les icônes', (tester) async {
    tester.view.physicalSize = const Size(_size, _size);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Icône classique (anciens Android) : fond + bus.
    await _render(
      tester,
      'assets/icon/app_icon.png',
      const DecoratedBox(
        decoration: _background,
        child: Center(child: BusMark(size: 700)),
      ),
    );
    // Icône adaptative : fond et bus séparés, le système découpe la forme.
    await _render(
      tester,
      'assets/icon/app_icon_background.png',
      const DecoratedBox(
        decoration: _background,
        child: SizedBox.expand(),
      ),
    );
    await _render(
      tester,
      'assets/icon/app_icon_foreground.png',
      const Center(child: BusMark(size: 660)),
    );
  });
}
