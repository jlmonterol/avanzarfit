// Genera el ícono y el logo de arranque de iOS a partir de assets/images.
//
// Uso, desde la carpeta del proyecto: dart run tool/ios_icon.dart
//
// iOS redondea el ícono por su cuenta y no admite transparencia: las esquinas
// blancas del original se rellenan con el color del borde más cercano.
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const _assets = 'ios/Runner/Assets.xcassets';

void main() {
  final source = img.decodeJpg(File('assets/images/AvanzarFIT_1024x1024.jpeg').readAsBytesSync())!;
  final size = source.width;
  final full = img.Image(width: size, height: size);
  // Un poco más adentro que el borde redondeado, para no arrastrar blanco.
  const inset = 6.0;
  final radius = size * 0.225;
  for (final p in full) {
    final cx = (p.x + .5).clamp(inset + radius, size - inset - radius).toDouble();
    final cy = (p.y + .5).clamp(inset + radius, size - inset - radius).toDouble();
    final dx = p.x + .5 - cx, dy = p.y + .5 - cy;
    final d = math.sqrt(dx * dx + dy * dy);
    final k = d > radius ? radius / d : 1.0;
    final s = source.getPixel(
      (cx + dx * k).floor().clamp(0, size - 1),
      (cy + dy * k).floor().clamp(0, size - 1),
    );
    p.setRgb(s.r, s.g, s.b);
  }
  _write('$_assets/AppIcon.appiconset/AppIcon.png',
      img.copyResize(full, width: 1024, height: 1024, interpolation: img.Interpolation.average));

  final logo = img.decodePng(File('assets/images/logo_simbolo.png').readAsBytesSync())!;
  for (final (scale, suffix) in [(1, ''), (2, '@2x'), (3, '@3x')]) {
    _write('$_assets/LaunchImage.imageset/LaunchImage$suffix.png',
        img.copyResize(logo, width: 168 * scale, interpolation: img.Interpolation.average));
  }
}

void _write(String path, img.Image image) {
  File(path).writeAsBytesSync(img.encodePng(image));
  stdout.writeln('$path ${image.width}x${image.height}');
}
