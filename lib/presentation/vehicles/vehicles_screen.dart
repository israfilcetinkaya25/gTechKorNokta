import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../domain/algorithms/vehicle_defaults.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/vehicle.dart';
import '../common/widgets.dart';
import '../radar/radar_view.dart';

IconData vehicleIcon(VehicleType t) => switch (t) {
  VehicleType.car => Icons.directions_car_outlined,
  VehicleType.motorcycle => Icons.two_wheeler,
  VehicleType.minibus => Icons.airport_shuttle_outlined,
  VehicleType.panelVan => Icons.airport_shuttle_outlined,
  VehicleType.pickup => Icons.fire_truck_outlined,
  VehicleType.truck => Icons.local_shipping_outlined,
  VehicleType.bus => Icons.directions_bus_outlined,
  VehicleType.tractor => Icons.local_shipping_outlined,
  VehicleType.tractorTrailer => Icons.rv_hookup,
  VehicleType.constructionMachine => Icons.construction,
  VehicleType.custom => Icons.build_circle_outlined,
};

String newProfileId() => 'user_${DateTime.now().microsecondsSinceEpoch}';

/// Araç profili yönetimi: seçme, oluşturma, kopyalama, silme, içe/dışa
/// aktarma.
class VehiclesScreen extends ConsumerWidget {
  const VehiclesScreen({super.key});

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final text = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.vehImportTitle),
        content: TextField(
          controller: text,
          maxLines: 8,
          decoration: InputDecoration(hintText: l.vehImportHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, text.text),
            child: Text(l.importAction),
          ),
        ],
      ),
    );
    if (raw == null || raw.trim().isEmpty) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final profile = VehicleProfile.fromJson(json);
      final errors = profile.geometry.validate();
      if (errors.isNotEmpty) {
        throw FormatException(l.geometryError(errors.first));
      }
      // İçe alınan profil her zaman yeni bir kullanıcı profili olur; mevcut
      // kayıtların üzerine yazılmaz.
      await ref
          .read(customProfilesProvider.notifier)
          .save(profile.copyWith(id: newProfileId(), builtIn: false));
      if (context.mounted) showSnack(context, l.saved);
    } catch (e) {
      if (context.mounted) {
        showSnack(
          context,
          l.vehImportInvalid(e is FormatException ? e.message : '$e'),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final profiles = ref.watch(allProfilesProvider);
    final active = ref.watch(activeProfileProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.titleVehicleProfiles),
        actions: [
          IconButton(
            tooltip: l.importAction,
            onPressed: () => _import(context, ref),
            icon: const Icon(Icons.file_download_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/vehicles/edit/new'),
        icon: const Icon(Icons.add),
        label: Text(l.vehNewProfile),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
        itemCount: profiles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final p = profiles[i];
          return _ProfileCard(
            key: ValueKey('profile_${p.id}'),
            profile: p,
            isActive: p.id == active.id,
          );
        },
      ),
    );
  }
}

class _ProfileCard extends ConsumerWidget {
  const _ProfileCard({
    super.key,
    required this.profile,
    required this.isActive,
  });

  final VehicleProfile profile;
  final bool isActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final p = profile;
    final g = p.geometry;
    void activate() => ref
        .read(settingsProvider.notifier)
        .change((s) => s.copyWith(activeProfileId: p.id));

    Future<void> onMenu(String action) async {
      switch (action) {
        case 'edit':
          context.push('/vehicles/edit/${p.id}');
        case 'copy':
          await ref
              .read(customProfilesProvider.notifier)
              .save(
                p.copyWith(
                  id: newProfileId(),
                  name: l.vehCopySuffix(p.name),
                  builtIn: false,
                ),
              );
          if (context.mounted) showSnack(context, l.saved);
        case 'export':
          final json = const JsonEncoder.withIndent('  ').convert(p.toJson());
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l.vehExportTitle),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: SelectableText(
                    json,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: json));
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      showSnack(context, l.copiedToClipboard);
                    }
                  },
                  child: Text(l.duplicate),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l.close),
                ),
              ],
            ),
          );
        case 'delete':
          if (isActive) {
            showSnack(context, l.vehCannotDeleteActive);
            return;
          }
          final ok = await confirmDialog(
            context,
            title: l.confirmDeleteTitle,
            body: l.confirmDeleteBody(p.name),
          );
          if (ok) {
            await ref.read(customProfilesProvider.notifier).delete(p.id);
            if (context.mounted) showSnack(context, l.deleted);
          }
      }
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isActive
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
          width: isActive ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: activate,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 84,
                child: IgnorePointer(
                  child: RadarView(
                    profile: p,
                    classLabel: l.objectClass,
                    interactive: false,
                    viewRange:
                        (g.length + (g.trailer?.length ?? 0)) * 0.62 + 1.5,
                    layers: const RadarLayers(lanes: false, zones: false),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(vehicleIcon(p.type), size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            p.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l.vehicleType(p.type)} · '
                      '${l.vehDimensions(g.length.toStringAsFixed(2), g.width.toStringAsFixed(2))}',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      '${l.vehSensorCount('${p.sensors.length}')} · '
                      '${l.vehZoneCount('${p.zones.length}')}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (isActive)
                          TagChip(
                            l.vehIsActive,
                            color: theme.colorScheme.primary,
                          ),
                        TagChip(p.builtIn ? l.vehBuiltIn : l.vehCustom),
                        if (p.dataQuality == DataQuality.sample)
                          TagChip(l.sampleTag),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: onMenu,
                itemBuilder: (_) => [
                  if (!p.builtIn)
                    PopupMenuItem(value: 'edit', child: Text(l.edit)),
                  PopupMenuItem(value: 'copy', child: Text(l.duplicate)),
                  PopupMenuItem(value: 'export', child: Text(l.exportAction)),
                  if (!p.builtIn)
                    PopupMenuItem(value: 'delete', child: Text(l.delete)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Profil oluşturma/düzenleme: ad, tür ve geometri. Ölçüler değiştikçe
/// risk bölgeleri ve sensör yerleşimi yeniden türetilir ve önizlenir.
class VehicleEditorScreen extends ConsumerStatefulWidget {
  const VehicleEditorScreen({super.key, required this.profileId});

  /// 'new' ise yeni profil.
  final String profileId;

  @override
  ConsumerState<VehicleEditorScreen> createState() =>
      _VehicleEditorScreenState();
}

class _VehicleEditorScreenState extends ConsumerState<VehicleEditorScreen> {
  late VehicleProfile _base;
  late VehicleType _type;
  late bool _hasTrailer;
  final _c = <String, TextEditingController>{};
  List<String> _errors = const [];
  bool _nameError = false;

  @override
  void initState() {
    super.initState();
    final all = ref.read(allProfilesProvider);
    final existing = all.where((p) => p.id == widget.profileId);
    if (existing.isNotEmpty && !existing.first.builtIn) {
      _base = existing.first;
    } else {
      final template = ref.read(activeProfileProvider);
      _base = template.copyWith(
        id: newProfileId(),
        name: '',
        brand: '',
        model: '',
        builtIn: false,
        autoZones: true,
        autoSensors: true,
        dataQuality: DataQuality.userMeasured,
      );
    }
    _type = _base.type;
    final g = _base.geometry;
    final t = g.trailer;
    _hasTrailer = t != null;
    void set(String k, Object v) => _c[k] = TextEditingController(
      text: v is double ? _num(v) : v.toString(),
    );
    set('name', _base.name);
    set('brand', _base.brand);
    set('model', _base.model);
    set('width', g.width);
    set('height', g.height);
    set('wheelbase', g.wheelbase);
    set('front', g.frontOverhang);
    set('rear', g.rearOverhang);
    set('radius', g.minTurnRadius);
    set('tLength', t?.length ?? 13.6);
    set('tWidth', t?.width ?? 2.55);
    set('tKingpin', t?.kingpinToAxle ?? 7.7);
    for (final c in _c.values) {
      c.addListener(() => setState(() {}));
    }
  }

  static String _num(double v) {
    final s = v.toStringAsFixed(2);
    return s.endsWith('0') ? v.toStringAsFixed(1) : s;
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _d(String k) => double.tryParse(_c[k]!.text.replaceAll(',', '.'));

  /// Formdaki değerlerden profil üretir; sayı geçersizse null.
  VehicleProfile? _build() {
    final vals = {
      for (final k in [
        'width',
        'height',
        'wheelbase',
        'front',
        'rear',
        'radius',
      ])
        k: _d(k),
    };
    if (vals.values.any((v) => v == null)) return null;
    TrailerGeometry? trailer;
    if (_hasTrailer) {
      final tl = _d('tLength'), tw = _d('tWidth'), tk = _d('tKingpin');
      if (tl == null || tw == null || tk == null) return null;
      final old = _base.geometry.trailer;
      trailer = TrailerGeometry(
        length: tl,
        width: tw,
        hitchX: old?.hitchX ?? vals['wheelbase']! * 0.15,
        kingpinToAxle: tk,
        frontOverhang: old?.frontOverhang ?? 1.2,
      );
    }
    final geometry = VehicleGeometry(
      // Uzunluk diğer ölçülerden türetilir; tutarsız giriş olamaz.
      length: vals['wheelbase']! + vals['front']! + vals['rear']!,
      width: vals['width']!,
      height: vals['height']!,
      wheelbase: vals['wheelbase']!,
      frontOverhang: vals['front']!,
      rearOverhang: vals['rear']!,
      minTurnRadius: vals['radius']!,
      trailer: trailer,
    );
    return VehicleDefaults.regenerate(
      VehicleProfile(
        id: _base.id,
        name: _c['name']!.text.trim(),
        brand: _c['brand']!.text.trim(),
        model: _c['model']!.text.trim(),
        type: _type,
        geometry: geometry,
        sensors: _base.sensors,
        zones: _base.zones,
        dataQuality: _base.dataQuality == DataQuality.sample
            ? DataQuality.userMeasured
            : _base.dataQuality,
        autoZones: _base.autoZones,
        autoSensors: _base.autoSensors,
      ),
    );
  }

  Future<void> _save() async {
    final l = context.l10n;
    final p = _build();
    final errors = p == null ? ['invalidNumber'] : p.geometry.validate();
    final nameError = _c['name']!.text.trim().isEmpty;
    setState(() {
      _errors = errors;
      _nameError = nameError;
    });
    if (p == null || errors.isNotEmpty || nameError) return;
    await ref.read(customProfilesProvider.notifier).save(p);
    if (!mounted) return;
    showSnack(context, l.saved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final preview = _build();
    final valid = preview != null && preview.geometry.validate().isEmpty;
    Widget num(String key, String label) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: _c[key],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: 'm',
          errorText: _d(key) == null ? l.errInvalidNumber : null,
        ),
      ),
    );
    Widget pair(Widget a, Widget b) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: 10),
        Expanded(child: b),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.titleGeometryEditor),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(l.save, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SizedBox(
            height: 230,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: valid
                  ? RadarView(
                      profile: preview,
                      classLabel: l.objectClass,
                      layers: const RadarLayers(coverage: true, lanes: false),
                    )
                  : Center(child: Text(l.errInvalidNumber)),
            ),
          ),
          if (valid)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${l.vehLength}: ${Fmt.m(preview.geometry.length, digits: 2)} · '
                '${l.vehMaxSteer}: ${Fmt.deg(preview.geometry.maxSteerAngle)} · '
                '${l.vehSensorCount('${preview.sensors.length}')} · '
                '${l.vehZoneCount('${preview.zones.length}')}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          for (final e in _errors)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                e == 'invalidNumber' ? l.errInvalidNumber : l.geometryError(e),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _c['name'],
            decoration: InputDecoration(
              labelText: l.vehName,
              errorText: _nameError ? l.errNameRequired : null,
            ),
          ),
          const SizedBox(height: 10),
          pair(
            TextField(
              controller: _c['brand'],
              decoration: InputDecoration(labelText: l.vehBrand),
            ),
            TextField(
              controller: _c['model'],
              decoration: InputDecoration(labelText: l.vehModel),
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<VehicleType>(
            value: _type,
            decoration: InputDecoration(labelText: l.vehType),
            items: [
              for (final t in VehicleType.values)
                DropdownMenuItem(value: t, child: Text(l.vehicleType(t))),
            ],
            onChanged: (t) => setState(() => _type = t ?? _type),
          ),
          SectionTitle(l.titleGeometryEditor),
          pair(num('wheelbase', l.vehWheelbase), num('width', l.vehWidth)),
          pair(
            num('front', l.vehFrontOverhang),
            num('rear', l.vehRearOverhang),
          ),
          pair(num('height', l.vehHeight), num('radius', l.vehTurnRadius)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.vehHasTrailer),
            value: _hasTrailer,
            onChanged: (v) => setState(() => _hasTrailer = v),
          ),
          if (_hasTrailer) ...[
            pair(
              num('tLength', l.vehTrailerLength),
              num('tWidth', l.vehTrailerWidth),
            ),
            num('tKingpin', l.vehKingpinToAxle),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
