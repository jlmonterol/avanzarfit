import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:avanzarfit/features/profile/data/photo_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  const phone = Size(400, 860);

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.text('Completa tu perfil'));
    await tester.pumpAndSettle();
  }

  /// Desplaza la lista del perfil hasta [key] (se construye a demanda).
  Future<void> scrollTo(WidgetTester tester, String key) async {
    // Un campo con el foco volvería a desplazar la lista hacia él.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(Key(key)), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<T> query<T>(WidgetTester tester, Future<T> Function() f) => inApp(tester, f);

  testWidgets('guardar el perfil avisa y vuelve al inicio', (tester) async {
    await pumpApp(tester, phone);
    await openProfile(tester);
    await tester.enterText(find.byKey(const Key('profile.firstName')), 'Ana');
    await scrollTo(tester, 'profile.save');
    await tester.tap(find.byKey(const Key('profile.save')));
    await tester.pumpAndSettle();

    expect(find.text('Perfil guardado'), findsOneWidget);
    expect(find.text('Hola, Ana'), findsOneWidget);
    expect(find.text('Rutina de hoy'), findsOneWidget);
    expect(find.byKey(const Key('profile.firstName')), findsNothing);
  });

  testWidgets('la foto de perfil se toma en Perfil y aparece en el inicio', (tester) async {
    final photos = MemoryPhotoStore();
    final db = await pumpApp(tester, phone, photos: photos);
    // Sin foto: el inicio muestra el ícono genérico.
    final avatar = find.byKey(const Key('profile.avatar'));
    expect(tester.widget<CircleAvatar>(avatar).foregroundImage, isNull);

    await openProfile(tester);
    await tester.tap(find.byKey(const Key('profile.avatar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photo.camera')));
    await tester.pumpAndSettle();

    final profile = await query(tester, () => db.select(db.profiles).getSingle());
    expect(profile.photo, isNotNull);
    expect(photos.files.keys, [profile.photo]);

    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(tester.widget<CircleAvatar>(find.byKey(const Key('profile.avatar'))).foregroundImage,
        isNotNull);

    // Quitarla borra el archivo.
    await tester.tap(find.byKey(const Key('profile.avatar')));
    await tester.pumpAndSettle();
    expect(find.text('Perfil'), findsOneWidget);
    await tester.tap(find.byKey(const Key('profile.avatar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photo.remove')));
    await tester.pumpAndSettle();
    expect(photos.files, isEmpty);
  });

  testWidgets('sin cámara solo se ofrece elegir una imagen', (tester) async {
    await pumpApp(tester, phone, picker: FakePhotoPicker(camera: false));
    await openProfile(tester);
    await tester.tap(find.byKey(const Key('profile.avatar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('photo.camera')), findsNothing);
    expect(find.byKey(const Key('photo.gallery')), findsOneWidget);
  });

  testWidgets('fotos de progreso: registrar, ver y comparar dos fechas', (tester) async {
    final photos = MemoryPhotoStore();
    final db = await pumpApp(tester, phone, photos: photos);
    await openProfile(tester);

    await scrollTo(tester, 'photos.add');
    await tester.tap(find.byKey(const Key('photos.add')));
    await tester.pumpAndSettle();

    // Sin fotos no se puede guardar.
    await tester.tap(find.byKey(const Key('photos.save')));
    await tester.pumpAndSettle();
    expect(find.text('Agrega al menos una foto.'), findsOneWidget);

    for (final slot in ['photos.slot.front', 'photos.slot.side']) {
      await tester.tap(find.byKey(Key(slot)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo.gallery')));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.byKey(const Key('photos.save')));
    await tester.tap(find.byKey(const Key('photos.save')));
    await tester.pumpAndSettle();

    final first = await query(tester, () => db.select(db.progressPhotos).getSingle());
    expect(first.front, isNotNull);
    expect(first.side, isNotNull);
    expect(photos.files.length, 2);
    expect(find.byKey(Key('photos.recent.${first.id}')), findsOneWidget);

    // Un registro anterior, para comparar.
    await query(
      tester,
      () => PhotoRepository(db, photos).saveProgressPhoto(
        date: DateTime(2026, 9, 1),
        front: PhotoChange.set(testJpeg(color: 5)),
        side: PhotoChange.keep,
      ),
    );
    await tester.pumpAndSettle();
    await scrollTo(tester, 'photos.all');
    await tester.tap(find.byKey(const Key('photos.all')));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('photos.compareMode')));
    await tester.pumpAndSettle();
    final entries = await query(tester, () => db.select(db.progressPhotos).get());
    for (final e in entries) {
      await tester.tap(find.byKey(Key('photos.entry.${e.id}')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('photos.compare')));
    await tester.pumpAndSettle();
    expect(find.text('Comparar fotos'), findsOneWidget);
    expect(find.textContaining('días de diferencia'), findsOneWidget);
    // El registro de septiembre no tiene lateral.
    await tester.tap(find.text('Lateral'));
    await tester.pumpAndSettle();
    expect(find.text('Sin foto'), findsOneWidget);

    // Eliminar un registro borra sus archivos.
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photos.compareMode')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('photos.entry.${first.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photos.delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photos.delete.confirm')));
    await tester.pumpAndSettle();
    expect(await query(tester, () => db.select(db.progressPhotos).get()), hasLength(1));
    expect(photos.files.length, 1);
  });

  testWidgets('la copia exportada es un ZIP con las fotos', (tester) async {
    final files = FakeFileIo();
    final photos = MemoryPhotoStore();
    final db = await pumpApp(tester, phone, files: files, photos: photos);
    await query(tester, () => PhotoRepository(db, photos).setProfilePhoto(testJpeg()));
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'settings.group.backup');
    await tester.scrollUntilVisible(find.byKey(const Key('settings.backup.export')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.byKey(const Key('settings.backup.export')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings.backup.export')));
    await tester.pumpAndSettle();

    final zip = files.saved.values.single;
    expect(zip.sublist(0, 2), [0x50, 0x4B]);

    // Reemplazar con la copia muestra cuántas fotos trae y las conserva.
    files.toOpen = zip;
    ScaffoldMessenger.of(tester.element(find.byKey(const Key('settings.backup.import'))))
        .removeCurrentSnackBar();
    await tester.ensureVisible(find.byKey(const Key('settings.backup.import')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings.backup.import')));
    await tester.pumpAndSettle();
    expect(find.text('1 foto'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backup.mode.replace')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup.replace.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Copia importada.'), findsOneWidget);
    final profile = await query(tester, () => db.select(db.profiles).getSingle());
    expect(photos.files.keys, [profile.photo]);
  });
}
