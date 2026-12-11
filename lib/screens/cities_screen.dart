import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cities.dart';
import '../services/location_service.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../utils/weather_codes.dart';

/// Lista das 33 cidades, com busca, favoritas e situação atual (batch API).
class CitiesScreen extends ConsumerStatefulWidget {
  const CitiesScreen({super.key});

  @override
  ConsumerState<CitiesScreen> createState() => _CitiesScreenState();
}

class _CitiesScreenState extends ConsumerState<CitiesScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final regionAsync = ref.watch(regionSnapshotProvider);
    final selectedId = ref.watch(selectedCityIdProvider);
    final favorites = ref.watch(favoritesProvider);
    final detectedCities = ref.watch(detectedCitiesProvider);
    final detecting = ref.watch(locationDetectingProvider);

    final temps = <String, (double?, int?)>{};
    regionAsync.whenData((snapshot) {
      for (final rc in snapshot.cities) {
        temps[rc.city.id] = (rc.currentTemp, rc.currentCode);
      }
    });

    final matches = _filtered(_query);
    final showGrouped = _query.trim().isEmpty;

    final favoriteCities =
        allCities.where((c) => favorites.contains(c.id)).toList();

    return RefreshIndicator(
      color: AppColors.amber,
      backgroundColor: context.cl.sheet,
      onRefresh: () async {
        ref.invalidate(regionSnapshotProvider);
        try {
          await ref.read(regionSnapshotProvider.future);
        } catch (_) {}
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 26),
        children: [
          Text(
            'Cidades',
            style: TextStyle(
              color: context.cl.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '33 cidades monitoradas · toque para acompanhar',
            style: TextStyle(color: context.cl.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(height: 12),

          // ── Busca ──────────────────────────────────────────────
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            inputFormatters: [LengthLimitingTextInputFormatter(60)],
            textInputAction: TextInputAction.search,
            style: TextStyle(color: context.cl.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Buscar cidade… (ex.: Novo Hamburgo)',
              hintStyle: TextStyle(color: context.cl.textTertiary),
              prefixIcon: Icon(Icons.search, color: context.cl.textSecondary),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: Icon(Icons.close, color: context.cl.textSecondary),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
              filled: true,
              fillColor: context.cl.fillFaint,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: context.cl.hairline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: context.cl.hairline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.amber, width: 1.4),
              ),
            ),
          ),
          if (_query.trim().isEmpty) ...[
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: detecting ? null : () => _onUseLocation(context, ref),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.sky.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.sky.withValues(alpha: 0.35),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Icon(Icons.near_me_rounded,
                        color: AppColors.sky, size: 20),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Usar minha localização',
                              style: TextStyle(
                                  color: AppColors.sky,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700)),
                          Text('Detecta a cidade coberta mais próxima',
                              style: TextStyle(
                                  color: Color(0xFF9CC4E8), fontSize: 10)),
                        ],
                      ),
                    ),
                    if (detecting)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.sky),
                      )
                    else
                      const Icon(Icons.chevron_right_rounded,
                          color: AppColors.sky),
                  ],
                ),
              ),
            ),
          ],
          if (regionAsync.isLoading) ...[
            const SizedBox(height: 10),
            const LinearProgressIndicator(
              minHeight: 2,
              backgroundColor: Colors.transparent,
              color: AppColors.amber,
            ),
          ],
          const SizedBox(height: 16),

          // ── Conteúdo ───────────────────────────────────────────
          if (!showGrouped) ...[
            if (matches.isEmpty)
              _EmptyResult(query: _query)
            else
              ...matches.map((c) => _CityTile(
                    city: c,
                    temp: temps[c.id]?.$1,
                    code: temps[c.id]?.$2,
                    isFavorite: favorites.contains(c.id),
                    isSelected: c.id == selectedId,
                  )),
          ] else ...[
            if (favoriteCities.isNotEmpty) ...[
              _GroupHeader(
                label: 'Favoritas',
                count: favoriteCities.length,
                icon: Icons.star_rounded,
                tint: AppColors.amber,
              ),
              ...favoriteCities.map((c) => _CityTile(
                    city: c,
                    temp: temps[c.id]?.$1,
                    code: temps[c.id]?.$2,
                    isFavorite: true,
                    isSelected: c.id == selectedId,
                  )),
              const SizedBox(height: 14),
            ],
            if (detectedCities.isNotEmpty) ...[
              _GroupHeader(
                label: 'Detectadas por GPS',
                count: detectedCities.length,
                icon: Icons.near_me_rounded,
                tint: AppColors.sky,
              ),
              ...detectedCities.map((id) {
                final city = cityById(id);
                return _DetectedTile(
                  city: city,
                  temp: temps[id]?.$1,
                  code: temps[id]?.$2,
                  isFavorite: favorites.contains(id),
                  isSelected: id == selectedId,
                );
              }),
              const SizedBox(height: 14),
            ],
            for (final region in Region.values) ...[
              _GroupHeader(
                label: region.label,
                count: citiesOf(region).length,
                icon: region == Region.valeDosSinos
                    ? Icons.terrain_rounded
                    : Icons.location_city_rounded,
                tint: region == Region.valeDosSinos
                    ? AppColors.ok
                    : AppColors.cyan,
              ),
              ...citiesOf(region).map((c) => _CityTile(
                    city: c,
                    temp: temps[c.id]?.$1,
                    code: temps[c.id]?.$2,
                    isFavorite: favorites.contains(c.id),
                    isSelected: c.id == selectedId,
                  )),
              const SizedBox(height: 14),
            ],
          ],
          const SizedBox(height: 4),
          Text(
            regionAsync.maybeWhen(
              data: (s) =>
                  'Atualizado ${TimeOfDay.fromDateTime(s.fetchedAt).format(context)} · Open-Meteo',
              orElse: () => 'Coordenadas © OpenStreetMap · Open-Meteo',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
                color: context.cl.textTertiary, fontSize: 9.5),
          ),
        ],
      ),
    );
  }

  Future<void> _onUseLocation(BuildContext context, WidgetRef ref) async {
    final res = await useMyLocation(ref);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (res.outcome) {
      case LocationOutcome.ok:
        final km = res.distanceKm?.round() ?? 0;
        messenger.showSnackBar(SnackBar(
          content: Text('Localização: ${res.city!.name} ($km km) — acompanhando.'),
          behavior: SnackBarBehavior.floating,
        ));
        break;
      case LocationOutcome.serviceDisabled:
        messenger.showSnackBar(const SnackBar(
          content: Text('Ative o GPS (localização) do aparelho e tente de novo.'),
        ));
        break;
      case LocationOutcome.denied:
        messenger.showSnackBar(const SnackBar(
          content: Text('Permita o acesso à localização para detectar sua cidade.'),
        ));
        break;
      case LocationOutcome.deniedForever:
        messenger.showSnackBar(const SnackBar(
          content: Text('Permissão negada — libere em Configurações → Apps → ClimaSul → Permissões.'),
        ));
        break;
      case LocationOutcome.unavailable:
        messenger.showSnackBar(const SnackBar(
          content: Text('Não foi possível detectar agora. Verifique sua conexão e tente de novo.'),
        ));
        break;
    }
  }

  List<City> _filtered(String query) {
    final q = _stripAccents(query.trim().toLowerCase());
    if (q.isEmpty) return allCities;
    return allCities
        .where((c) => _stripAccents(c.name.toLowerCase()).contains(q))
        .toList();
  }

  static String _stripAccents(String input) {
    const map = {
      'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a',
      'é': 'e', 'ê': 'e', 'è': 'e', 'ë': 'e',
      'í': 'i', 'î': 'i', 'ì': 'i', 'ï': 'i',
      'ó': 'o', 'ô': 'o', 'õ': 'o', 'ò': 'o', 'ö': 'o',
      'ú': 'u', 'û': 'u', 'ù': 'u', 'ü': 'u',
      'ç': 'c', 'ñ': 'n',
    };
    final buffer = StringBuffer();
    for (final ch in input.split('')) {
      buffer.write(map[ch] ?? ch);
    }
    return buffer.toString();
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.label,
    required this.count,
    required this.icon,
    required this.tint,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 14, color: tint),
          const SizedBox(width: 6),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: context.cl.textSecondary.withValues(alpha: 0.9),
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
            decoration: BoxDecoration(
              color: context.cl.fillFaint,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                  color: context.cl.textTertiary,
                  fontSize: 9,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _CityTile extends ConsumerWidget {
  const _CityTile({
    required this.city,
    required this.temp,
    required this.code,
    required this.isFavorite,
    required this.isSelected,
  });

  final City city;
  final double? temp;
  final int? code;
  final bool isFavorite;
  final bool isSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = code == null ? null : weatherInfo(code!);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.amber.withValues(alpha: 0.08)
            : context.cl.fillFaint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? AppColors.amber.withValues(alpha: 0.55)
              : context.cl.hairline,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          ref.read(selectedCityIdProvider.notifier).select(city.id);
          ref.read(tabIndexProvider.notifier).state = 0;
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city.name,
                      style: TextStyle(
                        color: isSelected
                            ? context.cl.sunInk
                            : context.cl.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      city.region.label,
                      style: TextStyle(
                          color: context.cl.textTertiary, fontSize: 9.5),
                    ),
                  ],
                ),
              ),
              if (isSelected) ...[
                const Icon(Icons.check_circle,
                    size: 16, color: AppColors.amber),
                const SizedBox(width: 10),
              ],
              if (info != null) ...[
                Icon(info.icon, size: 21, color: weatherIconColor(code!)),
                const SizedBox(width: 8),
              ],
              SizedBox(
                width: 42,
                child: Text(
                  temp == null ? '—°' : '${temp!.round()}°',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.cl.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: isFavorite ? 'Remover dos favoritos' : 'Favoritar',
                icon: Icon(
                  isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: isFavorite ? AppColors.amber : context.cl.textTertiary,
                ),
                onPressed: () =>
                    ref.read(favoritesProvider.notifier).toggle(city.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tile da seção "Detectadas por GPS": como _CityTile, mas com botão
/// para remover a cidade do histórico de detecções.
class _DetectedTile extends ConsumerWidget {
  const _DetectedTile({
    required this.city,
    required this.temp,
    required this.code,
    required this.isFavorite,
    required this.isSelected,
  });

  final City city;
  final double? temp;
  final int? code;
  final bool isFavorite;
  final bool isSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = code == null ? null : weatherInfo(code!);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.sky.withValues(alpha: 0.10)
            : context.cl.fillFaint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppColors.sky.withValues(alpha: 0.55) : context.cl.hairline,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          ref.read(selectedCityIdProvider.notifier).select(city.id);
          ref.read(tabIndexProvider.notifier).state = 0;
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 4, 11),
          child: Row(
            children: [
              Icon(Icons.near_me_rounded, size: 16, color: AppColors.sky),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  city.name,
                  style: TextStyle(
                    color: context.cl.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (info != null) ...[
                Icon(info.icon, size: 18, color: weatherIconColor(code!)),
                const SizedBox(width: 6),
              ],
              SizedBox(
                width: 38,
                child: Text(
                  temp == null ? '—°' : '${temp!.round()}°',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.cl.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: isFavorite ? 'Remover dos favoritos' : 'Favoritar',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 20,
                  color: isFavorite ? AppColors.amber : context.cl.textTertiary,
                ),
                onPressed: () =>
                    ref.read(favoritesProvider.notifier).toggle(city.id),
              ),
              IconButton(
                tooltip: 'Remover das detectadas',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded,
                    size: 18, color: context.cl.textTertiary),
                onPressed: () =>
                    ref.read(detectedCitiesProvider.notifier).remove(city.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 46),
      child: Column(
        children: [
          Icon(Icons.location_off_outlined,
              size: 42, color: context.cl.textTertiary),
          const SizedBox(height: 12),
          Text(
            'Nenhuma cidade encontrada para “$query”',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: context.cl.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            'A cobertura atual: Vale dos Sinos e Grande Porto Alegre.',
            style: TextStyle(color: context.cl.textTertiary, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}
