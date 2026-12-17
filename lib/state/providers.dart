import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/cities.dart';
import '../models/weather.dart';
import '../services/alerts_engine.dart';
import '../services/inmet_official_service.dart';
import '../services/location_service.dart';
import '../services/open_meteo_service.dart';
import '../services/rainviewer_service.dart';
import '../utils/geo.dart';

// ── Serviços ─────────────────────────────────────────────────────────
final openMeteoServiceProvider =
    Provider<OpenMeteoService>((ref) => OpenMeteoService());

final rainViewerServiceProvider =
    Provider<RainViewerService>((ref) => RainViewerService());

// ── Navegação inferior ───────────────────────────────────────────────
final tabIndexProvider = StateProvider<int>((ref) => 0);

// ── Tema (persistido) ─────────────────────────────────────────────────
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.dark) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('theme_mode');
      if (saved == 'light') {
        state = ThemeMode.light;
      } else if (saved == 'dark') {
        state = ThemeMode.dark;
      } else if (saved == 'system') {
        state = ThemeMode.system;
      }
    } catch (_) {/* mantém escuro */}
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'theme_mode',
        mode == ThemeMode.light
            ? 'light'
            : mode == ThemeMode.system
                ? 'system'
                : 'dark',
      );
    } catch (_) {}
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
    (ref) => ThemeModeNotifier());

// ── Cidade selecionada (persistida) ──────────────────────────────────
class SelectedCityNotifier extends StateNotifier<String> {
  SelectedCityNotifier() : super('novo_hamburgo') {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('selected_city');
      if (saved != null && allCities.any((c) => c.id == saved)) {
        state = saved;
      }
    } catch (_) {/* mantém o padrão */}
  }

  Future<void> select(String id) async {
    if (!allCities.any((c) => c.id == id)) return;
    state = id;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_city', id);
    } catch (_) {}
  }
}

final selectedCityIdProvider =
    StateNotifierProvider<SelectedCityNotifier, String>(
        (ref) => SelectedCityNotifier());

final selectedCityProvider = Provider<City>((ref) {
  return cityById(ref.watch(selectedCityIdProvider));
});

// ── Cidades favoritas (persistidas) ──────────────────────────────────
class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super(const {'novo_hamburgo'}) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList('favorites');
      if (saved != null && saved.isNotEmpty) {
        state = saved.toSet();
      }
    } catch (_) {}
  }

  Future<void> toggle(String id) async {
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('favorites', next.toList());
    } catch (_) {}
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, Set<String>>(
        (ref) => FavoritesNotifier());

// ── Cidades detectadas por GPS (histórico local, máx. 6) ─────────────
class DetectedCitiesNotifier extends StateNotifier<List<String>> {
  DetectedCitiesNotifier() : super(const []) {
    _load();
  }

  static const _key = 'detected_cities';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_key);
      if (saved != null) {
        state = saved
            .where((id) => allCities.any((c) => c.id == id))
            .take(6)
            .toList();
      }
    } catch (_) {}
  }

  Future<void> add(String id) async {
    state = mergeDetected(state, id);
    await _persist();
  }

  Future<void> remove(String id) async {
    state = state.where((e) => e != id).toList();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, state);
    } catch (_) {}
  }
}

final detectedCitiesProvider =
    StateNotifierProvider<DetectedCitiesNotifier, List<String>>(
        (ref) => DetectedCitiesNotifier());

/// true enquanto uma detecção (GPS) está em andamento.
final locationDetectingProvider = StateProvider<bool>((ref) => false);

final locationServiceProvider =
    Provider<LocationService>((ref) => const LocationService());

/// Resultado de um "usar minha localização".
class UseLocationResult {
  const UseLocationResult(this.outcome, {this.city, this.distanceKm});

  final LocationOutcome outcome;
  final City? city;
  final double? distanceKm;
}

/// Detecta a cidade coberta mais próxima e a seleciona.
/// Nunca lança exceção: falhas viram [UseLocationResult] com outcome != ok.
Future<UseLocationResult> useMyLocation(WidgetRef ref) async {
  if (ref.read(locationDetectingProvider)) {
    return const UseLocationResult(LocationOutcome.unavailable);
  }
  ref.read(locationDetectingProvider.notifier).state = true;
  try {
    final result = await ref.read(locationServiceProvider).detect();
    if (result.position == null) {
      return UseLocationResult(result.outcome);
    }
    final nearest = nearestCityOf(
        result.position!.latitude, result.position!.longitude);
    await ref.read(selectedCityIdProvider.notifier).select(nearest.city.id);
    await ref.read(detectedCitiesProvider.notifier).add(nearest.city.id);
    return UseLocationResult(LocationOutcome.ok,
        city: nearest.city, distanceKm: nearest.distanceKm);
  } finally {
    ref.read(locationDetectingProvider.notifier).state = false;
  }
}

/// Detecção silenciosa no primeiro uso do app (sem cidade salva).
/// Retorna o resultado para a UI decidir se mostra feedback.
Future<UseLocationResult?> maybeAutoDetect(WidgetRef ref) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('auto_detect_done') ?? false) return null;
    await prefs.setBool('auto_detect_done', true);
    if (prefs.containsKey('selected_city')) return null;
    return await useMyLocation(ref);
  } catch (_) {
    return null;
  }
}

// ── Dados de clima ───────────────────────────────────────────────────

/// Incrementado a cada refresh forçado (timer de 30 min · voltar do background).
/// Enquanto for 0, o provider pode devolver o cache de até 30 min na hora.
final networkNonceProvider = StateProvider<int>((ref) => 0);

final weatherBundleProvider =
    FutureProvider.family<WeatherBundle, String>((ref, cityId) async {
  final nonce = ref.watch(networkNonceProvider);
  final service = ref.watch(openMeteoServiceProvider);
  return service.fetchBundle(cityById(cityId),
      bypassFreshCache: nonce > 0);
});

/// Força recarga completa via rede (previsão + região + INMET + radar).
void refreshAllData(WidgetRef ref) {
  ref.read(networkNonceProvider.notifier).state++;
  ref.invalidate(weatherBundleProvider);
  ref.invalidate(regionSnapshotProvider);
  ref.invalidate(inmetOfficialProvider);
  ref.invalidate(radarFramesProvider);
}

/// Panorama de todas as cidades cobertas (atual + 4 dias), em blocos de 50.
final regionSnapshotProvider =
    FutureProvider<RegionSnapshot>((ref) async {
  final service = ref.watch(openMeteoServiceProvider);
  return service.fetchRegion(allCities);
});

// ── Alertas (derivados da previsão) ──────────────────────────────────
final cityAlertsProvider =
    Provider.family<List<WeatherAlert>, String>((ref, cityId) {
  final async = ref.watch(weatherBundleProvider(cityId));
  return async.maybeWhen(
    data: (bundle) => evaluateBundle(cityById(cityId), bundle),
    orElse: () => const <WeatherAlert>[],
  );
});

final regionAlertsProvider = Provider<List<RegionAlertGroup>>((ref) {
  final async = ref.watch(regionSnapshotProvider);
  return async.maybeWhen(
    data: evaluateRegion,
    orElse: () => const <RegionAlertGroup>[],
  );
});

// ── Alertas oficiais do INMET ────────────────────────────────────────
final inmetOfficialServiceProvider =
    Provider<InmetOfficialService>((ref) => InmetOfficialService());

/// Feed oficial do INMET para RS, SC e PR (atualizado a cada ~10 min na fonte).
/// Falha → AsyncError; a UI cai graciosamente para a previsão automática.
final inmetOfficialProvider = FutureProvider<InmetOfficialFeed>((ref) async {
  final svc = ref.watch(inmetOfficialServiceProvider);
  return svc.fetchSulAlerts();
});

/// Total exibido no badge da aba Alertas (INMET oficiais + derivados).
final activeAlertCountProvider = Provider<int>((ref) {
  final selected = ref.watch(selectedCityIdProvider);
  final official = ref.watch(inmetOfficialProvider).maybeWhen(
        data: (feed) => feed.alerts.length,
        orElse: () => 0,
      );
  return official +
      ref.watch(cityAlertsProvider(selected)).length +
      ref.watch(regionAlertsProvider).length;
});

// ── Radar RainViewer ─────────────────────────────────────────────────
final radarFramesProvider = FutureProvider<RadarFrames>((ref) {
  return ref.watch(rainViewerServiceProvider).fetchFrames();
});
