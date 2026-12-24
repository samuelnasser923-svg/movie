// Deterministic 60 fps, high-resolution capture of the Movies app UI.
//
// This widget test drives the real app (real widgets, fonts, assets and
// gesture recognizers) through a scripted demo flow and renders every frame
// of the phone screen to an intermediate video via ffmpeg.
//
// It also writes `timeline.json` with the frame-accurate positions of every
// touch, so the compositor can draw a matching touch indicator on top.
//
// Run from the project root:
//   flutter test tools/demo/render_demo_test.dart ^
//     --dart-define=OUT_DIR=<dir> ^
//     --dart-define=FFMPEG=<ffmpeg.exe> ^
//     --dart-define=PROJECT_ROOT=<project root> ^
//     --dart-define=MATERIAL_FONTS_DIR=<flutter material_fonts dir>
//
// Debug mode (fast, no video; dumps PNG snapshots of key frames):
//   ... --dart-define=DEBUG_SNAPSHOTS=true --dart-define=PIXEL_RATIO=1
//       --dart-define=SNAPSHOT_EVERY=6
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/main.dart';

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

const String outDir = String.fromEnvironment('OUT_DIR');
const String projectRoot = String.fromEnvironment(
  'PROJECT_ROOT',
  defaultValue: '.',
);
const String materialFontsDir = String.fromEnvironment('MATERIAL_FONTS_DIR');
const String ffmpegPath = String.fromEnvironment('FFMPEG');
const bool debugSnapshots = bool.fromEnvironment('DEBUG_SNAPSHOTS');
const int snapshotEvery = int.fromEnvironment('SNAPSHOT_EVERY');
const int pixelRatio = int.fromEnvironment('PIXEL_RATIO', defaultValue: 3);

const int fps = 60;
const int frameDurMicros = 16667; // 60.0012 fps
const Size logicalSize = Size(390, 844);
const int pixelWidth = 1170; // 390 * 3
const int pixelHeight = 2532; // 844 * 3

// ---------------------------------------------------------------------------
// Fonts & images
// ---------------------------------------------------------------------------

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
}

// ---------------------------------------------------------------------------
// Easing
// ---------------------------------------------------------------------------

double easeInOutCubic(double t) {
  if (t <= 0) return 0;
  if (t >= 1) return 1;
  return t < 0.5 ? 4 * t * t * t : 1 - _pow3(-2 * t + 2) / 2;
}

double _pow3(double x) => x * x * x;

// ---------------------------------------------------------------------------
// Recorder
// ---------------------------------------------------------------------------

class Recorder {
  Recorder(this.tester, this.key, this.ffmpeg, {this.snapshots = const <int>{}});

  final WidgetTester tester;
  final GlobalKey key;
  final Process? ffmpeg;
  final Set<int> snapshots;

  int frame = -1;
  final Stopwatch watch = Stopwatch()..start();
  final List<Map<String, Object?>> events = <Map<String, Object?>>[];
  final Map<String, int> phases = <String, int>{};

  Duration _ts(int f) => Duration(microseconds: f * frameDurMicros);

  Future<void> shoot() async {
    frame++;
    final RenderRepaintBoundary boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;

    if (debugSnapshots) {
      if (snapshots.contains(frame)) {
        await tester.runAsync(() async {
          final ui.Image image =
              await boundary.toImage(pixelRatio: pixelRatio.toDouble());
          final ByteData? png =
              await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          Directory(outDir).createSync(recursive: true);
          File('$outDir/snap_${frame.toString().padLeft(4, '0')}.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      return;
    }

    await tester.runAsync(() async {
      final ui.Image image =
          await boundary.toImage(pixelRatio: pixelRatio.toDouble());
      final ByteData? data =
          await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
      image.dispose();
      ffmpeg!.stdin.add(data!.buffer.asUint8List());
      await ffmpeg!.stdin.flush();
    });
    if (frame % 60 == 0) {
      stdout.writeln(
        '  frame $frame  (${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)} s elapsed)',
      );
    }
  }

  Future<void> tick([int n = 1]) async {
    for (int i = 0; i < n; i++) {
      await tester.pump(const Duration(microseconds: frameDurMicros));
      await shoot();
    }
  }

  void phase(String name) {
    phases[name] = frame;
    snapshots.add(frame);
    if (debugSnapshots) {
      File('$outDir/phases.log').writeAsStringSync(
        '$name: frame $frame (${(frame / fps).toStringAsFixed(2)} s)\n',
        mode: FileMode.append,
      );
    }
  }

  /// Tap at logical [p]: pointer down for [holdFrames], then up.
  /// Returns the frame index of the touch-down frame.
  Future<int> tap(Offset p, {int holdFrames = 6, String label = 'tap'}) async {
    final int start = frame + 1;
    final TestGesture g = await tester.createGesture(
      pointer: 1,
      kind: PointerDeviceKind.touch,
    );
    await g.down(p, timeStamp: _ts(start));
    await tick(); // down frame
    for (int i = 1; i < holdFrames; i++) {
      await g.moveTo(p, timeStamp: _ts(start + i));
      await tick();
    }
    final int upFrame = frame + 1;
    await g.up(timeStamp: _ts(upFrame));
    events.add(<String, Object?>{
      'type': 'tap',
      'label': label,
      'x': p.dx,
      'y': p.dy,
      'startFrame': start,
      'endFrame': frame,
      'releaseFrame': upFrame,
    });
    return start;
  }

  /// Drag from [from] to [to] over [moveFrames] frames (eased), then release.
  /// The caller is responsible for pumping settle frames afterwards.
  Future<void> drag({
    required Offset from,
    required Offset to,
    required int moveFrames,
    required String label,
    double Function(double)? curve,
  }) async {
    final double Function(double) ease = curve ?? easeInOutCubic;
    final int start = frame + 1;
    final TestGesture g = await tester.createGesture(
      pointer: 1,
      kind: PointerDeviceKind.touch,
    );
    final List<List<double>> points = <List<double>>[
      <double>[from.dx, from.dy],
    ];
    await g.down(from, timeStamp: _ts(start));
    await tick(); // down frame
    for (int i = 1; i <= moveFrames; i++) {
      final double p = ease(i / moveFrames);
      final Offset target = Offset.lerp(from, to, p)!;
      await g.moveTo(target, timeStamp: _ts(start + i));
      await tick();
      points.add(<double>[
        double.parse(target.dx.toStringAsFixed(2)),
        double.parse(target.dy.toStringAsFixed(2)),
      ]);
    }
    final int releaseFrame = frame + 1;
    await g.up(timeStamp: _ts(releaseFrame));
    events.add(<String, Object?>{
      'type': 'drag',
      'label': label,
      'startFrame': start,
      'endFrame': frame,
      'releaseFrame': releaseFrame,
      'points': points,
    });
  }
}

// ---------------------------------------------------------------------------
// Demo script
// ---------------------------------------------------------------------------

void main() {
  testWidgets('render Movies demo frames', (WidgetTester tester) async {
    tester.view.physicalSize = logicalSize * pixelRatio.toDouble();
    tester.view.devicePixelRatio = pixelRatio.toDouble();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.runAsync(loadFonts);
    Directory(outDir).createSync(recursive: true);

    Process? ffmpeg;
    IOSink? ffmpegLog;
    if (!debugSnapshots) {
      final String videoPath = '$outDir/app_capture.mp4';
      ffmpeg = await Process.start(ffmpegPath, <String>[
        '-y',
        '-hide_banner',
        '-loglevel', 'error',
        '-f', 'rawvideo',
        '-pix_fmt', 'rgba',
        '-s', '${pixelWidth}x$pixelHeight',
        '-r', '$fps',
        '-i', '-',
        '-an',
        '-c:v', 'libx264',
        '-preset', 'veryfast',
        '-crf', '5',
        '-pix_fmt', 'yuv420p',
        '-color_range', 'tv',
        '-colorspace', 'bt709',
        '-color_primaries', 'bt709',
        '-color_trc', 'bt709',
        '-movflags', '+faststart',
        videoPath,
      ]);
      ffmpegLog = File('$outDir/ffmpeg_render.log').openWrite();
      ffmpeg.stderr.transform(utf8.decoder).listen(ffmpegLog.write);
    }

    final GlobalKey boundaryKey = GlobalKey();
    final Recorder r = Recorder(
      tester,
      boundaryKey,
      ffmpeg,
      snapshots: <int>{
        if (debugSnapshots && snapshotEvery > 0)
          for (int i = 0; i < 800; i += snapshotEvery) i,
      },
    );

    await tester.pumpWidget(
      RepaintBoundary(key: boundaryKey, child: const MoviesApp()),
    );
    await precacheAll(tester);
    await tester.pump();
    await r.shoot(); // frame 0: onboarding
    r.phase('onboarding');

    // --- Onboarding hold ---------------------------------------------------
    await r.tick(64); // frames 1..64

    // --- Tap "Explore Now" -------------------------------------------------
    final int tapFrame = await r.tap(
      const Offset(195, 790),
      holdFrames: 6,
      label: 'explore',
    );
    r.phase('tap_explore');
    stdout.writeln('tap down at frame $tapFrame');

    // First frame after release: home is mounted, make sure its posters are
    // decoded before we capture the fade transition.
    await tester.pump(const Duration(microseconds: frameDurMicros));
    await precacheAll(tester);
    await r.shoot(); // first transition frame
    await r.tick(17); // rest of the 300 ms fade (18 frames total)
    r.phase('home');
    stdout.writeln('home visible at frame ${r.frame}');

    // --- Home hold ---------------------------------------------------------
    await r.tick(64);

    // --- Carousel: swipe left (1917 -> The Winter Soldier) -----------------
    r.phase('carousel_1');
    await r.drag(
      from: const Offset(332, 300),
      to: const Offset(62, 300),
      moveFrames: 22,
      label: 'carousel-1',
    );
    await r.tick(34); // snap settle
    r.phase('carousel_1_done');
    await r.tick(40);

    // --- Carousel: swipe right (The Winter Soldier -> 1917) ----------------
    r.phase('carousel_2');
    await r.drag(
      from: const Offset(58, 300),
      to: const Offset(330, 300),
      moveFrames: 22,
      label: 'carousel-2',
    );
    await r.tick(34);
    r.phase('carousel_2_done');
    await r.tick(36);

    // --- Carousel: swipe right (1917 -> Baby Driver) -----------------------
    r.phase('carousel_3');
    await r.drag(
      from: const Offset(58, 300),
      to: const Offset(330, 300),
      moveFrames: 22,
      label: 'carousel-3',
    );
    await r.tick(34);
    r.phase('carousel_3_done');
    await r.tick(50);

    // --- Scroll down to the Action collection ------------------------------
    r.phase('scroll');
    await r.drag(
      from: const Offset(195, 615),
      to: const Offset(195, 415),
      moveFrames: 26,
      label: 'scroll-down',
    );
    await r.tick(36);
    r.phase('scrolled');
    await r.tick(30);

    // --- Action row: swipe left --------------------------------------------
    r.phase('action');
    await r.drag(
      from: const Offset(332, 632),
      to: const Offset(70, 632),
      moveFrames: 24,
      label: 'action-1',
    );
    await r.tick(34);
    r.phase('action_done');
    await r.tick(84);

    // --- Wrap up -----------------------------------------------------------
    r.phase('end');
    stdout.writeln(
      'Captured ${r.frame + 1} frames in ${(r.watch.elapsedMilliseconds / 1000).toStringAsFixed(1)} s',
    );

    File('$outDir/timeline.json').writeAsStringSync(
      const JsonEncoder.withIndent(' ').convert(<String, Object?>{
        'fps': fps,
        'frameDurMicros': frameDurMicros,
        'logicalSize': <double>[logicalSize.width, logicalSize.height],
        'pixelRatio': pixelRatio.toDouble(),
        'pixelSize': <int>[pixelWidth, pixelHeight],
        'totalFrames': r.frame + 1,
        'phases': r.phases,
        'events': r.events,
      }),
    );

    if (ffmpeg != null) {
      await ffmpeg.stdin.close();
      final int code = await ffmpeg.exitCode;
      await ffmpegLog!.close();
      stdout.writeln('ffmpeg exited with code $code');
      expect(code, 0, reason: 'ffmpeg render failed');
    }
  });
}
