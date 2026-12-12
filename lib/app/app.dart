import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'l10n_ext.dart';
import 'providers.dart';
import 'router.dart';
import 'session_controller.dart';
import 'theme.dart';

class GTechApp extends ConsumerStatefulWidget {
  const GTechApp({super.key, this.initialLocation = '/'});

  final String initialLocation;

  @override
  ConsumerState<GTechApp> createState() => _GTechAppState();
}

class _GTechAppState extends ConsumerState<GTechApp>
    with WidgetsBindingObserver {
  late final GoRouter _router = createRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Uygulama arka plana geçince oturum duraklatılır: pil tüketimi azalır
    // ve dönüşte simülasyon zamanı sıçramaz.
    if (state == AppLifecycleState.paused) {
      ref.read(sessionProvider.notifier).pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    final locale = ref.watch(settingsProvider.select((s) => s.localeCode));
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      locale: Locale(locale == 'en' ? 'en' : 'tr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
