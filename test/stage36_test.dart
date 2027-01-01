import 'package:avanzarfit/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('los textos con cantidades distinguen uno de varios', () {
    final es = lookupAppLocalizations(const Locale('es'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(es.workoutTotals(1, '340 kg'), '1 serie · 340 kg');
    expect(es.workoutTotals(0, '0 kg'), '0 series · 0 kg');
    expect(en.workoutTotals(1, '340 kg'), '1 set · 340 kg');
    expect(es.finishOnlyDoneHint(1, 1), 'Se guarda 1 serie. La pendiente no cuenta.');
    expect(es.finishOnlyDoneHint(9, 5), 'Se guardan 9 series. Las 5 pendientes no cuentan.');
    expect(en.finishOnlyDoneHint(1, 2), "1 set is saved. The 2 pending ones don't count.");
    expect(es.backupCounts(1, 1, 1, 1), '1 sesión · 1 rutina · 1 ejercicio propio · 1 registro de peso');
    expect(es.backupCounts(2, 0, 3, 4), '2 sesiones · 0 rutinas · 3 ejercicios propios · 4 registros de peso');
    expect(es.bilboEndedNoBest(1, 15), 'Lograste 1 repetición, menos del mínimo de 15.');
    expect(es.bilboCycleSummary(1, '40 kg', '40 kg', 20), '1 sesión · de 40 kg a 40 kg · empezó con 20 reps');
  });
}
