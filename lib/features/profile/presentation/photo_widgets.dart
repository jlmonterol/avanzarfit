import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/photos/photo_picker.dart';
import '../../../core/photos/photo_store.dart';
import '../../../l10n/app_localizations.dart';
import '../data/profile_repository.dart';

/// Opciones al tocar una foto.
enum _PhotoAction { camera, gallery, remove }

/// Pregunta de dónde sacar la foto (cámara, galería o archivo) y la
/// devuelve lista para guardar. Si [onRemove] no es null, ofrece quitarla.
/// Devuelve null si se canceló, se quitó o falló (con aviso).
Future<Uint8List?> choosePhoto(
  BuildContext context,
  WidgetRef ref, {
  bool square = false,
  VoidCallback? onRemove,
}) async {
  final l = AppLocalizations.of(context);
  final picker = ref.read(photoPickerProvider);
  final camera = await picker.hasCamera();
  if (!context.mounted) return null;

  final action = await showModalBottomSheet<_PhotoAction>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (camera)
            ListTile(
              key: const Key('photo.camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l.photoTake),
              onTap: () => Navigator.pop(context, _PhotoAction.camera),
            ),
          ListTile(
            key: const Key('photo.gallery'),
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l.photoChoose),
            onTap: () => Navigator.pop(context, _PhotoAction.gallery),
          ),
          if (onRemove != null)
            ListTile(
              key: const Key('photo.remove'),
              leading: const Icon(Icons.delete_outline),
              title: Text(l.photoRemove),
              onTap: () => Navigator.pop(context, _PhotoAction.remove),
            ),
        ],
      ),
    ),
  );
  if (action == null || !context.mounted) return null;
  if (action == _PhotoAction.remove) {
    onRemove!();
    return null;
  }

  final source = action == _PhotoAction.camera ? PhotoSource.camera : PhotoSource.gallery;
  final messenger = ScaffoldMessenger.of(context);
  var processing = false;
  try {
    final raw = await picker.pick(context, source);
    if (raw == null) return null;
    // Reducir una foto grande toma un momento: avisar mientras tanto.
    processing = true;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.photoProcessing), duration: const Duration(minutes: 1)));
    final bytes = await picker.process(raw, square: square);
    messenger.hideCurrentSnackBar();
    return bytes;
  } catch (_) {
    if (processing) messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(l.photoError)));
    return null;
  }
}

/// Foto de perfil redonda; sin foto, las iniciales o un ícono.
class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({super.key, this.radius = 28, this.onTap});
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final store = ref.watch(photoStoreProvider);
    final scheme = Theme.of(context).colorScheme;
    final photo = profile?.photo;
    final initials = [profile?.firstName ?? '', profile?.lastName ?? '']
        .where((s) => s.trim().isNotEmpty)
        .map((s) => s.trim()[0].toUpperCase())
        .join();

    final avatar = CircleAvatar(
      key: const Key('profile.avatar'),
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      foregroundImage: photo == null
          ? null
          : ResizeImage(store.image(photo), width: (radius * 4).round(), policy: ResizeImagePolicy.fit),
      child: initials.isEmpty
          ? Icon(Icons.person, size: radius)
          : Text(initials, style: TextStyle(fontSize: radius * 0.7, fontWeight: FontWeight.w600)),
    );
    if (onTap == null) return avatar;
    return Semantics(
      button: true,
      child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: avatar),
    );
  }
}

/// Miniatura de una foto guardada (o un recuadro vacío).
class PhotoThumb extends ConsumerWidget {
  const PhotoThumb({
    super.key,
    required this.name,
    this.width,
    this.height,
    this.cacheWidth = 400,
    this.fit = BoxFit.cover,
    this.emptyLabel,
  });

  final String? name;
  final double? width;
  final double? height;
  final int cacheWidth;
  final BoxFit fit;
  final String? emptyLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final store = ref.watch(photoStoreProvider);
    final empty = Container(
      width: width,
      height: height,
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(4),
      child: emptyLabel == null
          ? Icon(Icons.image_not_supported_outlined, color: scheme.onSurfaceVariant)
          : Text(emptyLabel!,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
    );
    final n = name;
    if (n == null) return empty;
    return Image(
      image: ResizeImage(store.image(n), width: cacheWidth, policy: ResizeImagePolicy.fit),
      width: width,
      height: height,
      fit: fit,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => empty,
    );
  }
}
