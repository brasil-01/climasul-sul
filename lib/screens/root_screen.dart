import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/location_service.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import 'alerts_screen.dart';
import 'cities_screen.dart';
import 'home_screen.dart';
import 'more_screen.dart';
import 'radar_screen.dart';

/// Shell do app: fundo azul profundo + navegação inferior de 5 destinos
/// (Início · Radar · Alertas · Cidades · Mais).
class RootScreen extends ConsumerStatefulWidget {
  const RootScreen({super.key});

  @override
  ConsumerState<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends ConsumerState<RootScreen>
    with WidgetsBindingObserver {
  static const _autoRefreshInterval = Duration(minutes: 30);
  static const _minResumeGap = Duration(minutes: 5);

  Timer? _timer;
  DateTime? _lastRefresh;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(_autoRefreshInterval, (_) => _refresh());
    // Primeiro uso (sem cidade salva): tenta detectar a localização.
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoDetect());
  }

  Future<void> _autoDetect() async {
    final res = await maybeAutoDetect(ref);
    if (!mounted || res == null) return;
    if (res.outcome == LocationOutcome.ok && res.city != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Localização detectada: ${res.city!.name} — acompanhando.'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Ao voltar do background, atualiza se os dados estiverem velhos (>5 min).
    if (state == AppLifecycleState.resumed &&
        (_lastRefresh == null ||
            DateTime.now().difference(_lastRefresh!) > _minResumeGap)) {
      _refresh();
    }
  }

  void _refresh() {
    _lastRefresh = DateTime.now();
    refreshAllData(ref);
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(tabIndexProvider);
    final alertCount = ref.watch(activeAlertCountProvider);

    return SkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: tab,
            children: const [
              HomeScreen(),
              RadarScreen(),
              AlertsScreen(),
              CitiesScreen(),
              MoreScreen(),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          height: 66,
          selectedIndex: tab,
          onDestinationSelected: (i) =>
              ref.read(tabIndexProvider.notifier).state = i,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Início',
            ),
            const NavigationDestination(
              icon: Icon(Icons.radar_outlined),
              selectedIcon: Icon(Icons.radar),
              label: 'Radar',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: alertCount > 0,
                label: Text('${alertCount > 9 ? '9+' : alertCount}'),
                child: const Icon(Icons.gpp_maybe_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: alertCount > 0,
                label: Text('${alertCount > 9 ? '9+' : alertCount}'),
                child: const Icon(Icons.gpp_maybe),
              ),
              label: 'Alertas',
            ),
            const NavigationDestination(
              icon: Icon(Icons.location_city_outlined),
              selectedIcon: Icon(Icons.location_city),
              label: 'Cidades',
            ),
            const NavigationDestination(
              icon: Icon(Icons.apps_outlined),
              selectedIcon: Icon(Icons.apps),
              label: 'Mais',
            ),
          ],
        ),
      ),
    );
  }
}
