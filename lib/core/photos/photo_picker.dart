import 'dart:async';
import 'dart:io';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

enum PhotoSource { camera, gallery }

/// Tamaño máximo del lado mayor de una foto de progreso y de la de perfil.
const progressPhotoMaxSide = 1600;
const avatarSize = 512;

/// Elige o toma una foto y la deja lista para guardar: JPEG, orientada y
/// reducida. En las pruebas se reemplaza.
class PhotoPicker {
  const PhotoPicker();

  /// Android e iOS usan la cámara del teléfono; Windows, la cámara del
  /// equipo si tiene una. En Linux solo se eligen archivos.
  Future<bool> hasCamera() async {
    if (Platform.isAndroid || Platform.isIOS) return true;
    if (!Platform.isWindows) return false;
    try {
      return (await CameraPlatform.instance.availableCameras()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Devuelve la imagen tal como viene, o null si se canceló.
  Future<Uint8List?> pick(BuildContext context, PhotoSource source) async {
    final Uint8List? raw;
    if (source == PhotoSource.camera && Platform.isWindows) {
      raw = await Navigator.of(context).push<Uint8List>(
        MaterialPageRoute(fullscreenDialog: true, builder: (_) => const CameraCaptureScreen()),
      );
    } else {
      final file = await ImagePicker().pickImage(
        source: source == PhotoSource.camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 2400,
        maxHeight: 2400,
        imageQuality: 95,
      );
      raw = await file?.readAsBytes();
    }
    return raw;
  }

  /// Deja la imagen lista para guardar, en segundo plano. Con [square]
  /// recorta al centro (foto de perfil).
  Future<Uint8List> process(Uint8List raw, {bool square = false}) =>
      compute(prepareJpeg, PhotoJob(raw, square ? avatarSize : progressPhotoMaxSide, square));
}

class PhotoJob {
  const PhotoJob(this.bytes, this.maxSide, this.square);
  final Uint8List bytes;
  final int maxSide;
  final bool square;
}

/// Decodifica cualquier formato común, aplica la orientación EXIF, recorta
/// si hace falta, reduce al tamaño máximo y codifica en JPEG (sin metadatos
/// de ubicación). Lanza [FormatException] si no es una imagen.
Uint8List prepareJpeg(PhotoJob job) {
  var image = img.decodeImage(job.bytes);
  if (image == null) throw const FormatException('not an image');
  image = img.bakeOrientation(image);
  if (job.square) {
    final side = image.width < image.height ? image.width : image.height;
    image = img.copyCrop(
      image,
      x: (image.width - side) ~/ 2,
      y: (image.height - side) ~/ 2,
      width: side,
      height: side,
    );
  }
  final longest = image.width > image.height ? image.width : image.height;
  if (longest > job.maxSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: job.maxSide, interpolation: img.Interpolation.average)
        : img.copyResize(image, height: job.maxSide, interpolation: img.Interpolation.average);
  }
  image.exif = img.ExifData();
  return img.encodeJpg(image, quality: 85);
}

final photoPickerProvider = Provider<PhotoPicker>((ref) => const PhotoPicker());

/// Cámara del computador (Windows): vista previa y botón para capturar.
class CameraCaptureScreen extends StatefulWidget {
  const CameraCaptureScreen({super.key});

  @override
  State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen> {
  final _camera = CameraPlatform.instance;
  List<CameraDescription> _cameras = const [];
  int _index = 0;
  int? _cameraId;
  double? _aspect;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      _cameras = await _camera.availableCameras();
      if (_cameras.isEmpty) throw CameraException('none', null);
      await _open();
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _open() async {
    final old = _cameraId;
    setState(() {
      _cameraId = null;
      _aspect = null;
    });
    if (old != null) await _camera.dispose(old);
    final id = await _camera.createCameraWithSettings(
      _cameras[_index],
      const MediaSettings(resolutionPreset: ResolutionPreset.veryHigh, enableAudio: false),
    );
    final initialized = _camera.onCameraInitialized(id).first;
    await _camera.initializeCamera(id);
    final event = await initialized;
    if (!mounted) {
      await _camera.dispose(id);
      return;
    }
    setState(() {
      _cameraId = id;
      _aspect = event.previewHeight == 0 ? null : event.previewWidth / event.previewHeight;
    });
  }

  Future<void> _capture() async {
    final id = _cameraId;
    if (id == null || _busy) return;
    setState(() => _busy = true);
    try {
      final file = await _camera.takePicture(id);
      final bytes = await file.readAsBytes();
      try {
        await File(file.path).delete();
      } catch (_) {}
      if (mounted) Navigator.pop(context, bytes);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    final id = _cameraId;
    if (id != null) unawaited(_camera.dispose(id));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final id = _cameraId;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(l.photoTake),
        actions: [
          if (_cameras.length > 1)
            IconButton(
              tooltip: l.photoSwitchCamera,
              icon: const Icon(Icons.cameraswitch_outlined),
              onPressed: () {
                _index = (_index + 1) % _cameras.length;
                _open().catchError((Object e) {
                  if (mounted) setState(() => _error = '$e');
                });
              },
            ),
        ],
      ),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.photoCameraError,
                    style: const TextStyle(color: Colors.white), textAlign: TextAlign.center),
              ),
            )
          : id == null
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: AspectRatio(
                    aspectRatio: _aspect ?? 4 / 3,
                    child: _camera.buildPreview(id),
                  ),
                ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: id == null || _error != null
          ? null
          : FloatingActionButton.large(
              tooltip: l.photoCapture,
              onPressed: _busy ? null : _capture,
              child: _busy ? const CircularProgressIndicator() : const Icon(Icons.camera_alt),
            ),
    );
  }
}
