// Genera los íconos de la app a partir de assets/images/AvanzarFIT_1024x1024.jpeg.
//
//   dart run tool/make_icons.dart
//
// - Escritorio (Windows .ico, Linux .png) y la pantalla Acerca de: la imagen
//   completa, con las esquinas blancas vueltas transparentes.
// - Android: ícono adaptable (fondo de color + logo sin el texto, dentro de
//   la zona segura que el teléfono no recorta) y los PNG clásicos.
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const source = 'assets/images/AvanzarFIT_1024x1024.jpeg';

void main() {
  final src = img.decodeJpg(File(source).readAsBytesSync())!;
  final n = src.width;

  // --- Imagen completa sin esquinas blancas ---------------------------------
  final full = roundedMask(src, radius: n * 0.205, inset: n * 0.004);
  writePng('assets/images/icon_512.png', img.copyResize(full, width: 512, interpolation: img.Interpolation.average));
  writePng('assets/images/icon_256.png', img.copyResize(full, width: 256, interpolation: img.Interpolation.average));
  final icoSizes = [16, 24, 32, 48, 64, 128, 256];
  File('windows/runner/resources/app_icon.ico').writeAsBytesSync(img.IcoEncoder().encodeImages([
    for (final s in icoSizes) img.copyResize(full, width: s, interpolation: img.Interpolation.average),
  ]));

  // --- Android ---------------------------------------------------------------
  // Color de fondo: el promedio de una zona sin logo.
  final bg = averageColor(src, (n * 0.12).round(), (n * 0.45).round(), (n * 0.06).round());
  final hex = [bg.$1, bg.$2, bg.$3].map((c) => c.toRadixString(16).padLeft(2, '0')).join();
  stdout.writeln('Color de fondo: #$hex');

  // Logo (la A, la barra y la flecha) sin el texto, con fondo transparente.
  final logoBox = (x: (n * 0.19).round(), y: (n * 0.22).round(), w: (n * 0.62).round(), h: (n * 0.47).round());
  final logo = extractLogo(img.copyCrop(src, x: logoBox.x, y: logoBox.y, width: logoBox.w, height: logoBox.h), bg);

  // Capa frontal de 108 dp: el logo ocupa la zona segura (círculo de 66 dp).
  const densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};
  for (final e in densities.entries) {
    final dir = 'android/app/src/main/res/mipmap-${e.key}';
    final layer = (108 * e.value).round();
    final safe = 66 * e.value;
    // Que la caja del logo quepa en el círculo seguro (por su diagonal).
    final diag = math.sqrt(logo.width * logo.width + logo.height * logo.height);
    // Las esquinas de la caja del logo están casi vacías: se puede pasar
    // un poco del círculo sin que se corte nada visible.
    final scale = safe * 1.15 / diag;
    final fg = img.Image(width: layer, height: layer, numChannels: 4);
    final scaled = img.copyResize(logo,
        width: (logo.width * scale).round(), interpolation: img.Interpolation.average);
    img.compositeImage(fg, scaled,
        dstX: (layer - scaled.width) ~/ 2, dstY: (layer - scaled.height) ~/ 2);
    writePng('$dir/ic_launcher_foreground.png', fg);

    // PNG clásico (Android viejo): cuadro redondeado con el logo más grande.
    final legacy = (48 * e.value).round();
    final square = img.Image(width: legacy, height: legacy, numChannels: 4);
    img.fill(square, color: img.ColorRgba8(bg.$1, bg.$2, bg.$3, 255));
    final big = img.copyResize(logo,
        width: (legacy * 0.8).round(), interpolation: img.Interpolation.average);
    img.compositeImage(square, big,
        dstX: (legacy - big.width) ~/ 2, dstY: (legacy - big.height) ~/ 2);
    writePng('$dir/ic_launcher.png', roundedMask(square, radius: legacy * 0.2, inset: 0));
  }
  Directory('android/app/src/main/res/mipmap-anydpi-v26').createSync();
  File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml').writeAsStringSync('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
''');
  File('android/app/src/main/res/values/ic_launcher_background.xml').writeAsStringSync('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#$hex</color>
</resources>
''');
  stdout.writeln('Listo.');
}

void writePng(String path, img.Image image) {
  File(path).writeAsBytesSync(img.encodePng(image));
  stdout.writeln('  $path (${image.width}x${image.height})');
}

/// Copia con transparencia fuera de un cuadro de esquinas redondeadas, con
/// borde suavizado.
img.Image roundedMask(img.Image src, {required double radius, required double inset}) {
  final out = img.Image(width: src.width, height: src.height, numChannels: 4);
  final w = src.width.toDouble(), h = src.height.toDouble();
  for (var y = 0; y < src.height; y++) {
    for (var x = 0; x < src.width; x++) {
      final px = x + 0.5, py = y + 0.5;
      // Distancia con signo al borde del rectángulo redondeado.
      final cx = (px - w / 2).abs() - (w / 2 - inset - radius);
      final cy = (py - h / 2).abs() - (h / 2 - inset - radius);
      final ox = math.max(cx, 0.0), oy = math.max(cy, 0.0);
      final d = math.sqrt(ox * ox + oy * oy) + math.min(math.max(cx, cy), 0.0) - radius;
      final a = (0.5 - d).clamp(0.0, 1.0);
      final p = src.getPixel(x, y);
      out.setPixelRgba(x, y, p.r, p.g, p.b, (a * (src.numChannels == 4 ? p.a : 255)).round());
    }
  }
  return out;
}

(int, int, int) averageColor(img.Image src, int x0, int y0, int size) {
  var r = 0, g = 0, b = 0, count = 0;
  for (var y = y0; y < y0 + size; y++) {
    for (var x = x0; x < x0 + size; x++) {
      final p = src.getPixel(x, y);
      r += p.r.toInt();
      g += p.g.toInt();
      b += p.b.toInt();
      count++;
    }
  }
  return (r ~/ count, g ~/ count, b ~/ count);
}

/// Separa el logo (colores vivos) del fondo oscuro: la transparencia depende
/// de cuánto se aleja cada punto del color de fondo.
img.Image extractLogo(img.Image crop, (int, int, int) bg) {
  final out = img.Image(width: crop.width, height: crop.height, numChannels: 4);
  for (var y = 0; y < crop.height; y++) {
    for (var x = 0; x < crop.width; x++) {
      final p = crop.getPixel(x, y);
      // El fondo es oscuro (ningún canal pasa de ~60) y el logo es vivo (algún
      // canal pasa de ~110): la transparencia sale del canal más alto.
      final bright = math.max(p.r, math.max(p.g, p.b));
      final a = ((bright - 70) / 50).clamp(0.0, 1.0);
      if (a == 0) continue;
      // Quitar el tinte del fondo en los bordes semitransparentes.
      int un(num c, int b) => a >= 1 ? c.toInt() : ((c - b * (1 - a)) / a).round().clamp(0, 255);
      out.setPixelRgba(x, y, un(p.r, bg.$1), un(p.g, bg.$2), un(p.b, bg.$3), (a * 255).round());
    }
  }
  // Recortar al contenido.
  return img.trim(out, mode: img.TrimMode.transparent);
}
