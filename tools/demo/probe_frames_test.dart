// Probe: render app frames at high resolution from a widget test.
// Run: flutter test tools/demo/probe_frames_test.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/main.dart';

const String outDir = String.fromEnvironment(
  'OUT_DIR',
  defaultValue: 'demo_frames_probe',
);
const String projectRoot = String.fromEnvironment(
  'PROJECT_ROOT',
  defaultValue: '.',
);
const String materialFontsDir = String.fromEnvironment(
  'MATERIAL_FONTS_DIR',
  defaultValue: '',
);

const Size logicalSize = Size(390, 844);
const double pixelRatio = 3.0;

Future<void> loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final FontLoader loader = FontLoader(family);
    for (final String p in paths) {
      final Uint8List bytes = File(p).readAsBytesSync();
      loader.addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Poppins', <String>[
    '$projectRoot/assets/fonts/Poppins-Regular.ttf',
    '$projectRoot/assets/fonts/Poppins-SemiBold.ttf',
    '$projectRoot/assets/fonts/Poppins-Bold.ttf',
  ]);
  await load('Caveat', <String>['$projectRoot/assets/fonts/Caveat-Variable.ttf']);
  await load('CaveatBrush', <String>[
    '$projectRoot/assets/fonts/CaveatBrush-Regular.ttf',
  ]);
  await load('Anton', <String>['$projectRoot/assets/fonts/Anton-Regular.ttf']);
  await load('MaterialIcons', <String>[
    '$materialFontsDir/materialicons-regular.otf',
  ]);
}

Future<void> precacheAll(WidgetTester tester) async {
  await tester.runAsync(() async {
    final BuildContext context = tester.element(find.byType(MoviesApp));
    for (final Element e in find.byType(Image).evaluate()) {
      final Image img = e.widget as Image;
      await precacheImage(img.image, context);
    }
  });
  await tester.pump();
}

Future<void> capturePng(
  WidgetTester tester,
  GlobalKey key,
  String name,
) async {
  final RenderRepaintBoundary boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final ByteData? data =
        await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final Directory dir = Directory(outDir);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    File('$outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Future<void> captureRaw(WidgetTester tester, GlobalKey key, String file) async {
  final RenderRepaintBoundary boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final ByteData? data =
        await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
    image.dispose();
    final Directory dir = Directory(outDir);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    File('$outDir/$file').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('render onboarding and home frames', (WidgetTester tester) async {
    tester.view.physicalSize = logicalSize * pixelRatio;
    tester.view.devicePixelRatio = pixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.runAsync(loadFonts);

    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(key: key, child: const MoviesApp()),
    );
    await precacheAll(tester);
    final Stopwatch sw = Stopwatch()..start();
    await capturePng(tester, key, 'onboarding');
    debugPrint('png capture: ${sw.elapsedMilliseconds} ms');
    sw.reset();

    await tester.tap(find.text('Explore Now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 300));
    await precacheAll(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await capturePng(tester, key, 'home');
    debugPrint('png capture 2: ${sw.elapsedMilliseconds} ms');
    sw.reset();
    for (int i = 0; i < 5; i++) {
      await capturePng(tester, key, 'bench_png_$i');
    }
    debugPrint(
      'PNG @${pixelRatio}x: ${sw.elapsedMilliseconds / 5} ms/frame',
    );
    sw.reset();
    for (int i = 0; i < 5; i++) {
      await captureRaw(tester, key, 'bench_raw_$i.rgba');
    }
    debugPrint(
      'RAW @${pixelRatio}x: ${sw.elapsedMilliseconds / 5} ms/frame',
    );
  });
}
