import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../app/router.dart';

import '../../../core/labels.dart';
import '../../../core/units.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../data/photo_repository.dart';
import '../data/profile_repository.dart';
import 'body_weight_dialog.dart';
import 'photo_widgets.dart';
import 'progress_photos_screen.dart';

/// Perfil y peso corporal. Se abre desde Ajustes.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final settings = ref.watch(settingsProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle)),
      body: profile.isLoading || settings == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const _AvatarPicker(),
                    const SizedBox(height: 16),
                    _ProfileForm(
                      // Reconstruir el formulario si cambian las unidades.
                      key: ValueKey(settings.weightUnit),
                      profile: profile.value,
                      weightUnit: settings.weightUnit,
                      // Fotos y peso van antes de Guardar, para que se vean
                      // al bajar hasta el botón.
                      extra: [
                        const SizedBox(height: 24),
                        const ProgressPhotosCard(),
                        const SizedBox(height: 16),
                        _BodyWeightSection(weightUnit: settings.weightUnit),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Foto de perfil grande; al tocarla se cambia o se quita.
class _AvatarPicker extends ConsumerWidget {
  const _AvatarPicker();

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(photoRepositoryProvider);
    final hasPhoto = ref.read(profileProvider).value?.photo != null;
    final bytes = await choosePhoto(
      context,
      ref,
      square: true,
      onRemove: hasPhoto ? () => repo.setProfilePhoto(null) : null,
    );
    if (bytes != null) await repo.setProfilePhoto(bytes);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Tooltip(
        message: l.photoChange,
        child: Stack(
          children: [
            ProfileAvatar(radius: 56, onTap: () => _change(context, ref)),
            Positioned(
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  child: const Icon(Icons.photo_camera, size: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({super.key, this.profile, required this.weightUnit, this.extra = const []});
  final Profile? profile;
  final WeightUnit weightUnit;

  /// Secciones que van entre los datos y el botón Guardar (fuera del
  /// formulario: se guardan por su cuenta).
  final List<Widget> extra;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _first = TextEditingController(text: widget.profile?.firstName);
  late final _last = TextEditingController(text: widget.profile?.lastName);
  late final _height = TextEditingController(
    text: widget.profile?.heightCm == null
        ? ''
        : Units.format(Units.cmToDisplay(widget.profile!.heightCm!, widget.weightUnit), decimals: 1),
  );
  late DateTime? _birth = widget.profile?.birthDate;
  late Goal? _goal = widget.profile?.goal;
  late Sex? _sex = widget.profile?.sex;
  late Set<Discipline> _disciplines = {...?widget.profile?.disciplines};

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _height.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(now.year - 30),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) setState(() => _birth = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final heightText = Units.parse(_height.text);
    await ref
        .read(profileRepositoryProvider)
        .saveProfile(
          firstName: _first.text,
          lastName: _last.text,
          birthDate: _birth,
          heightCm: heightText == null ? null : Units.displayToCm(heightText, widget.weightUnit),
          goal: _goal,
          sex: _sex,
          disciplines: _disciplines,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).profileSaved)));
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('profile.firstName'),
                controller: _first,
                decoration: InputDecoration(labelText: l.profileFirstName),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _last,
                decoration: InputDecoration(labelText: l.profileLastName),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickBirthDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l.profileBirthDate,
                    suffixIcon: const Icon(Icons.cake_outlined),
                  ),
                  child: Text(
                    _birth == null
                        ? ''
                        : '${DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(_birth!)} · ${l.profileAge(ageAt(_birth!, DateTime.now()))}',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              NumberField(controller: _height, label: l.profileHeight(Units.heightLabel(widget.weightUnit))),
              const SizedBox(height: 20),
              Text(l.profileSex, style: theme.textTheme.titleSmall),
              Text(l.profileSexHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final x in Sex.values)
                    ChoiceChip(
                      key: Key('profile.sex.${x.name}'),
                      label: Text(x == Sex.male ? l.sexMale : l.sexFemale),
                      selected: _sex == x,
                      onSelected: (sel) => setState(() => _sex = sel ? x : null),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(l.profileGoal, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final g in Goal.values)
                    ChoiceChip(
                      label: Text(l.goal(g)),
                      selected: _goal == g,
                      onSelected: (sel) => setState(() => _goal = sel ? g : null),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(l.profileDisciplines, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final d in profileDisciplines)
                    FilterChip(
                      label: Text(l.discipline(d)),
                      selected: _disciplines.contains(d),
                      onSelected: (sel) => setState(() {
                        _disciplines = {..._disciplines};
                        sel ? _disciplines.add(d) : _disciplines.remove(d);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(l.profileHealthNote, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        ...widget.extra,
        const SizedBox(height: 24),
        FilledButton.icon(
          key: const Key('profile.save'),
          onPressed: _save,
          icon: const Icon(Icons.check),
          label: Text(l.save),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _BodyWeightSection extends ConsumerWidget {
  const _BodyWeightSection({required this.weightUnit});
  final WeightUnit weightUnit;

  Future<void> _add(BuildContext context, WidgetRef ref) => recordBodyWeight(context, ref, weightUnit);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final entries = ref.watch(bodyWeightsProvider).value ?? const [];
    final unit = Units.weightLabel(weightUnit);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(l.bodyWeightTitle, style: Theme.of(context).textTheme.titleMedium),
              trailing: FilledButton.tonalIcon(
                onPressed: () => _add(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l.bodyWeightAdd),
              ),
            ),
            if (entries.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(l.bodyWeightEmpty)),
            for (final e in entries.take(30))
              ListTile(
                dense: true,
                title: Text('${Units.format(Units.kgToDisplay(e.weightKg, weightUnit), decimals: 1)} $unit'),
                subtitle: Text([
                  formatDay(context, e.date),
                  if (e.muscleMassKg != null)
                    '${l.bodyMuscle} ${Units.format(Units.kgToDisplay(e.muscleMassKg!, weightUnit), decimals: 1)} $unit',
                  if (e.bodyFatPct != null) '${l.bodyFat} ${Units.format(e.bodyFatPct!, decimals: 1)} %',
                  if (e.skeletalMassKg != null)
                    '${l.bodySkeletal} ${Units.format(Units.kgToDisplay(e.skeletalMassKg!, weightUnit), decimals: 1)} $unit',
                ].join(' · ')),
                trailing: IconButton(
                  tooltip: l.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => ref.read(profileRepositoryProvider).deleteBodyWeight(e.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
