import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../core/app_theme.dart';
import '../models/scene.dart';

/// Draws one scene card (image + dim overlay + Bangla-safe on-screen text)
/// at a fixed 1280x720 and encodes a PNG. Fixed canvas = identical output on
/// every phone, no layout surprises in the final video.
class SceneCardRenderer {
  static const w = 1280.0, h = 720.0;

  Future<File> render(Scene scene, String outPath) async {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    final bgPaint = Paint()..color = AppTheme.bg;

    // 1) background: photo (cover-fit) or the app's dark gradient.
    if (scene.imagePath != null && File(scene.imagePath!).existsSync()) {
      final bytes = await File(scene.imagePath!).readAsBytes();
      final img = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 1280,
      ).then((c) => c.getNextFrame());
      final src = _coverRect(img.width, img.height);
      canvas.drawImageRect(
        img.image,
        src.src,
        src.dst,
        Paint()..filterQuality = FilterQuality.medium,
      );
      // dim the photo so white text pops
      canvas.drawRect(
        src.dst,
        Paint()
          ..color = const Color(0x96000A14)
          ..blendMode = BlendMode.srcOver,
      );
    } else {
      canvas.drawRect(
        const Offset(0, 0) & const Size(w, h),
        bgPaint,
      );
      _gradientBackdrop(canvas);
    }

    // 2) on-screen text, bottom-third, wrapped, stroke for legibility.
    if (scene.onScreenText.trim().isNotEmpty) {
      _drawCaption(canvas, scene.onScreenText);
    }

    final picture = rec.endRecording();
    final image = await picture.toImage(1280, 720);
    final data =
        await image.toByteData(format: ui.ImageByteFormat.png); // as bytes[]
    await File(outPath).writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
    return File(outPath);
  }

  void _gradientBackdrop(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.2, 0),
          Offset(w, h),
          [AppTheme.bg, AppTheme.surfaceHi],
        ),
    );
    // soft accent glow bottom-left, CapCut-style
    canvas.drawCircle(
      Offset(w * 0.18, h * 0.9),
      260,
      Paint()
        ..color = AppTheme.accent.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 90),
    );
    canvas.drawCircle(
      Offset(w * 0.85, h * 0.15),
      200,
      Paint()
        ..color = AppTheme.accentGrad.withValues(alpha: 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 90),
    );
  }

  /// Cover-fit math: scale the photo to fill 1280x720, center-crop.
  _CoverRect _coverRect(int iw, int ih) {
    final scale = math.max(w / iw, h / ih);
    final dw = iw * scale, dh = ih * scale;
    final dx = (w - dw) / 2, dy = (h - dh) / 2;
    return _CoverRect(
      src: Rect.fromLTWH(0, 0, iw.toDouble(), ih.toDouble()),
      dst: Rect.fromLTWH(dx, dy, dw, dh),
    );
  }

  void _drawCaption(Canvas canvas, String text) {
    final tp = _layoutText(text, 46, w - 160, FontWeight.w700);
    final y = h - 90 - (tp.height * tp.lineCount) / 2;
    // shadow/backplate
    final plate = Rect.fromLTWH(
      60,
      y - 22,
      w - 120,
      tp.height * tp.lineCount + 44,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plate, const Radius.circular(20)),
      Paint()..color = const Color(0x66060A12),
    );
    tp.paint(canvas, Offset(80, y));
  }

  TextPainter _layoutText(
      String text, double size, double boxW, FontWeight weight) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontSize: size,
          fontWeight: weight,
          height: 1.3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: boxW);
    return tp;
  }
}

class _CoverRect {
  final Rect src, dst;
  _CoverRect({required this.src, required this.dst});
}
