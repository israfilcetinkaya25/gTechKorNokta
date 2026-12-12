import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n_ext.dart';
import '../../app/session_controller.dart';
import '../../app/theme.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/risk.dart';

/// Ana gezinme iskeleti: telefonda alt gezinme çubuğu, geniş ekranda
/// (tablet/yatay) yan gezinme rayı.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _go(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      (Icons.dashboard_outlined, Icons.dashboard, l.navDashboard),
      (Icons.radar_outlined, Icons.radar, l.navRadar),
      (Icons.science_outlined, Icons.science, l.navSimulation),
      (Icons.local_shipping_outlined, Icons.local_shipping, l.navVehicles),
      (Icons.menu, Icons.menu_open, l.navMore),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final body = _ShellBody(shell: shell);
    if (wide) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _go,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final i in items)
                    NavigationRailDestination(
                      icon: Icon(i.$1),
                      selectedIcon: Icon(i.$2),
                      label: Text(i.$3),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: _go,
        destinations: [
          for (final i in items)
            NavigationDestination(
              icon: Icon(i.$1),
              selectedIcon: Icon(i.$2),
              label: i.$3,
            ),
        ],
      ),
    );
  }
}

/// Uyarı şeridi + etkin ekran. Şerit görünürken durum çubuğu boşluğunu şerit
/// kullanır; alttaki ekranın başlığı ikinci kez boşluk bırakmaz.
class _ShellBody extends ConsumerWidget {
  const _ShellBody({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(sessionProvider.select((s) => s.alerts.highest));
    final banner = ActiveAlertBanner.visibleFor(level);
    return Column(
      children: [
        if (banner) const ActiveAlertBanner(),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: banner,
            child: shell,
          ),
        ),
      ],
    );
  }
}

/// Etkin uyarıyı bütün ana ekranların üstünde gösteren şerit. Renk, simge
/// ve metin birlikte kullanılır.
class ActiveAlertBanner extends ConsumerWidget {
  const ActiveAlertBanner({super.key});

  static bool visibleFor(RiskLevel level) =>
      level != RiskLevel.none && level != RiskLevel.low;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(sessionProvider.select((s) => s.alerts));
    final output = ref.watch(sessionProvider.select((s) => s.output));
    final level = alerts.highest;
    if (!visibleFor(level)) return const SizedBox.shrink();
    final l = context.l10n;
    final style = RiskStyle.of(level);
    // Önce o seviyedeki tarafın açıklaması; yoksa (uyarı bekletme süresinde
    // ise) yalnızca taraf adı gösterilir.
    final sides = [
      for (final e in alerts.bySide.entries)
        if (e.value == level) l.side(e.key),
    ];
    var text = '${l.riskLevel(level)} · ${sides.join(', ')}';
    for (final a in output?.risk.assessments ?? const <RiskAssessment>[]) {
      if (alerts.levelFor(a.side) == level &&
          a.level == level &&
          a.primaryReason != null) {
        text =
            '${l.riskLevel(level)} · '
            '${l.reason(a.primaryReason!, a.side, a.objectClass)}';
        break;
      }
    }
    return Semantics(
      liveRegion: true,
      child: Material(
        color: style.color,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(style.icon, color: style.onColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: style.onColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
