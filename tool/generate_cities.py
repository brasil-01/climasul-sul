#!/usr/bin/env python3
"""Regera `lib/data/cities.dart` e `lib/data/ibge_codes.dart`.

Pipeline (sem chave, APIs públicas):
  1) IBGE — estimativas de população 2026 (SIDRA, tabela 6579, variável 9324),
     nível N6 (município), via https://servicodados.ibge.gov.br
  2) Seleção: municípios do RS/SC/PR com população >= 50.000, mais os 33
     municípios legados do piloto do Vale dos Sinos / RMPOA (mantidos sempre).
  3) Coordenadas dos municípios novos via Open-Meteo Geocoding
     (https://geocoding-api.open-meteo.com), validadas pelo estado (admin1).
     Os 33 legados mantêm as coordenadas Nominatim/OSM originais.

Uso:  python3 tool/generate_cities.py   (a partir da raiz do repo)
"""
import json, re, sys, time, unicodedata, urllib.request, urllib.parse
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
UF_ORDER = {'RS': 0, 'SC': 1, 'PR': 2}
UF_LABEL = {'RS': 'Rio Grande do Sul', 'SC': 'Santa Catarina', 'PR': 'Paraná'}
UF_REGION = {'RS': 'rs', 'SC': 'sc', 'PR': 'pr'}
MIN_POP = 50_000

# Os 33 municípios do piloto do Vale dos Sinos / RMPOA — sempre incluídos,
# com as coordenadas Nominatim/OSM originais (rev4).
LEGACY = [
    ('novo_hamburgo', 'Novo Hamburgo', -29.6906, -51.1429),
    ('sao_leopoldo', 'São Leopoldo', -29.7544, -51.1516),
    ('campo_bom', 'Campo Bom', -29.6781, -51.058),
    ('sapiranga', 'Sapiranga', -29.6392, -51.0069),
    ('estancia_velha', 'Estância Velha', -29.653, -51.172),
    ('portao', 'Portão', -29.6933, -51.2332),
    ('dois_irmaos', 'Dois Irmãos', -29.5836, -51.0898),
    ('ivoti', 'Ivoti', -29.5934, -51.1599),
    ('parobe', 'Parobé', -29.6243, -50.8312),
    ('igrejinha', 'Igrejinha', -29.5693, -50.7919),
    ('tres_coroas', 'Três Coroas', -29.5155, -50.7771),
    ('rolante', 'Rolante', -29.6528, -50.5769),
    ('nova_hartz', 'Nova Hartz', -29.5842, -50.9043),
    ('ararica', 'Araricá', -29.6169, -50.9291),
    ('presidente_lucena', 'Presidente Lucena', -29.5175, -51.1798),
    ('santa_maria_do_herval', 'Santa Maria do Herval', -29.4977, -50.9919),
    ('morro_reuter', 'Morro Reuter', -29.539, -51.0819),
    ('picada_cafe', 'Picada Café', -29.4464, -51.1367),
    ('tupandi', 'Tupandi', -29.4779, -51.4209),
    ('linha_nova', 'Linha Nova', -29.4677, -51.2001),
    ('taquara', 'Taquara', -29.6452, -50.7832),
    ('porto_alegre', 'Porto Alegre', -30.0325, -51.2304),
    ('canoas', 'Canoas', -29.9216, -51.18),
    ('esteio', 'Esteio', -29.8512, -51.1779),
    ('sapucaia_do_sul', 'Sapucaia do Sul', -29.8197, -51.1609),
    ('gravatai', 'Gravataí', -29.944, -50.9931),
    ('cachoeirinha', 'Cachoeirinha', -29.9493, -51.0899),
    ('viamao', 'Viamão', -30.0819, -51.0262),
    ('alvorada', 'Alvorada', -29.9981, -51.0773),
    ('guaiba', 'Guaíba', -30.1131, -51.3294),
    ('eldorado_do_sul', 'Eldorado do Sul', -29.9976, -51.3064),
    ('nova_santa_rita', 'Nova Santa Rita', -29.857, -51.2755),
    ('triunfo', 'Triunfo', -29.9408, -51.7192),
]

LEGACY_BY_NAME = {name: (cid, lat, lng) for cid, name, lat, lng in LEGACY}

def legacy_coords():
    return LEGACY_BY_NAME


def http_json(url, tries=3, timeout=60):
    last = None
    for _ in range(tries):
        try:
            with urllib.request.urlopen(url, timeout=timeout) as r:
                return json.load(r)
        except Exception as e:  # noqa: BLE001
            last = e; time.sleep(1)
    raise RuntimeError(f'Falha ao baixar {url}: {last}')

def load_population():
    url = ('https://servicodados.ibge.gov.br/api/v3/agregados/6579'
           '/periodos/-1/variaveis/9324?localidades=N6')
    data = http_json(url)
    out = {}
    for s in data[0]['resultados'][0]['series']:
        m = re.search(r' - ([A-Z]{2})$', s['localidade']['nome'])
        if not m or m.group(1) not in UF_ORDER:
            continue
        out[s['localidade']['id']] = {
            'ibge': int(s['localidade']['id']),
            'name': re.sub(r' - [A-Z]{2}$', '', s['localidade']['nome']).strip(),
            'uf': m.group(1),
            'pop': int(list(s['serie'].values())[0]),
        }
    return out

def slugify(name):
    s = unicodedata.normalize('NFD', name)
    s = ''.join(c for c in s if unicodedata.category(c) != 'Mn')
    return re.sub(r'[^a-z0-9]+', '_', s.lower()).strip('_')

def geocode(name, uf):
    url = 'https://geocoding-api.open-meteo.com/v1/search?' + urllib.parse.urlencode(
        {'name': name, 'count': 5, 'language': 'pt', 'country': 'BR'})
    results = http_json(url, timeout=30).get('results') or []
    exact = [r for r in results if (r.get('admin1') or '') == UF_LABEL[uf]]
    pick = exact[0] if exact else (results[0] if results else None)
    if not pick:
        return None
    return pick['latitude'], pick['longitude']

def main():
    south = load_population()
    print(f'Municípios do Sul na base IBGE: {len(south)}')
    legacy = legacy_coords()
    selected = {i: d for i, d in south.items() if d['pop'] >= MIN_POP or d['name'] in legacy}
    print(f'Selecionados (pop >= {MIN_POP} ∪ legados): {len(selected)}')

    items, used = [], set()
    for d in sorted(selected.values(), key=lambda d: (UF_ORDER[d['uf']], -d['pop'])):
        if d['name'] in legacy:
            cid, lat, lng = legacy[d['name']]
        else:
            coords = geocode(d['name'], d['uf'])
            time.sleep(0.12)
            if coords is None:
                print(f'  AVISO: sem geocode para {d["name"]} ({d["uf"]}), pulando')
                continue
            lat, lng = coords
            cid, n = slugify(d['name']), 2
            base = cid
            while cid in used:
                cid = f'{base}_{n}'; n += 1
        used.add(cid)
        items.append({**d, 'id': cid, 'lat': lat, 'lng': lng})
    items.sort(key=lambda d: (UF_ORDER[d['uf']], unicodedata.normalize('NFD', d['name'])))
    print('Com coordenadas:', len(items))

    e = lambda s: s.replace("'", "\\'")
    lat_c = sum(d['lat'] for d in items) / len(items)
    lng_c = sum(d['lng'] for d in items) / len(items)

    cities = [f"/// Registro estático das {len(items)} cidades monitoradas pelo ClimaSul —\n",
              "/// **Rio Grande do Sul, Santa Catarina e Paraná** (capitais + municípios\n",
              f"/// com população estimada >= {MIN_POP} (IBGE 2026), mais os 33 legados do piloto).\n",
              "/// Regerar com `python3 tool/generate_cities.py`. Malha ~11 km do Open-Meteo.\n",
              "library;\n\nenum Region { rs, sc, pr }\n\nextension RegionLabel on Region {\n",
              "  String get label => switch (this) {\n    Region.rs => 'Rio Grande do Sul',\n    Region.sc => 'Santa Catarina',\n    Region.pr => 'Paraná',\n  };\n}\n\n",
              "class City {\n  const City({\n    required this.id,\n    required this.name,\n    required this.region,\n    required this.latitude,\n    required this.longitude,\n  });\n\n  final String id;\n  final String name;\n  final Region region;\n  final double latitude;\n  final double longitude;\n}\n\n",
              "const List<City> allCities = [\n"]
    cur = None
    for d in items:
        if d['uf'] != cur:
            cur = d['uf']
            cities.append(f"  // ── {UF_LABEL[cur]}\n")
        cities.append("  City(id: '%s', name: '%s', region: Region.%s, latitude: %.4f, longitude: %.4f),\n" % (
            d['id'], e(d['name']), UF_REGION[d['uf']], round(d['lat'], 4), round(d['lng'], 4)))
    cities.append('];\n\n')
    cities.append("City cityById(String id) =>\n    allCities.firstWhere((c) => c.id == id, orElse: () => allCities.first);\n\n")
    cities.append("List<City> citiesOf(Region region) =>\n    allCities.where((c) => c.region == region).toList(growable: false);\n\n")
    cities.append(f"/// Centro da cobertura (enquadramento inicial do radar).\nconst double regionCenterLat = {lat_c:.4f};\nconst double regionCenterLng = {lng_c:.4f};\n")
    (ROOT / 'lib/data/cities.dart').write_text(''.join(cities), encoding='utf-8')

    ibge = ["/// Códigos IBGE dos municípios cobertos (IBGE — Serviços de Dados).\nlibrary;\n\n",
            "const Map<String, int> ibgeCodeByCityId = {\n"]
    for d in items:
        ibge.append("  '%s': %d, // %s (%s)\n" % (d['id'], d['ibge'], e(d['name']), d['uf']))
    ibge.append('};\n')
    (ROOT / 'lib/data/ibge_codes.dart').write_text(''.join(ibge), encoding='utf-8')
    print('OK — lib/data/cities.dart e lib/data/ibge_codes.dart regrados.')

if __name__ == '__main__':
    sys.exit(main())
