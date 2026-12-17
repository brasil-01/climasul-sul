# ClimaSul — O tempo da nossa região.

Aplicativo multiplataforma (Android · iOS · Web) de previsão do tempo para **todo o Sul do
Brasil — Rio Grande do Sul, Santa Catarina e Paraná** — com dados abertos e gratuitos do
[Open-Meteo](https://open-meteo.com) e avisos oficiais do **INMET**.

> **Cobertura (138 cidades):** capitais + municípios com população estimada ≥ 50 mil habitantes
> (IBGE 2026), mais os 33 municípios do piloto original do Vale dos Sinos / RMPOA
> (RS: 64 · SC: 36 · PR: 38).
> **Regenere a lista com `python3 tool/generate_cities.py`** — o pipeline baixa as estimativas
> de população do IBGE (SIDRA) e as coordenadas do Open-Meteo Geocoding, e reescreve
> `lib/data/cities.dart` e `lib/data/ibge_codes.dart`.

Sucessor do piloto regional [brasil-01/climasul](https://github.com/brasil-01/climasul) (Vale dos Sinos + RMPOA),
do qual este repositório herda todo o histórico.

## Marca

- **Wordmark:** Clima (#FFF/near-white sobre fundo escuro) + Sul (#FFC107 Amarelo Solar)
- **Tipografia:** Poppins ExtraBold (marca e títulos) · Inter (textos e dados)
- **Paleta oficial:** Azul Profundo `#082D5B` · Azul Confiança `#1976D2` · Azul Céu `#4FC3F7` ·
  Amarelo Solar `#FFC107` · Cinza Claro `#F5F7FA` · Verde Meteorológico `#20B486` · Vermelho Alerta `#E64B4B`
- **Tagline:** "O tempo da nossa região."

## Recursos

| Aba | O que faz |
|---|---|
| **Início** | Condição atual (temp, sensação, mín/máx, Umidade/Vento/Pressão), curva de temperatura e barras de chuva das próximas 24h, arco do sol, visibilidade/UV/nuvens/rajadas, qualidade do ar, previsão de 8 dias e chips de UV/AQI/chuva/atualização |
| **Radar** | Radar de precipitação RainViewer sobre mapa escuro (Esri World Dark Gray), animação dos últimos quadros, enquadramento automático da Região Sul e marcadores das 138 cidades |
| **Alertas** | **Avisos oficiais do INMET** para RS, SC e PR (amarelo/laranja/vermelho), cruzados por geocode IBGE com as cidades cobertas **+** alertas automáticos por regras sobre Open-Meteo (trovoada, chuva intensa, rajadas, calor, frio/geada, umidade, UV, nevoeiro) e panorama regional agregado |
| **Cidades** | Lista agrupada por estado (busca sem acentos), favoritas persistidas, temperatura atual de todas as cidades em **blocos de 50** à API, **detectadas por GPS** (máx. 6) e botão “Usar minha localização” |
| **Mais** | Sobre a marca, paleta oficial, fontes de dados e licenças, compartilhamento, avisos de emergência |

- UI escura "Azul Profundo" com vidro/glassmorphism · tema claro/escuro/sistema
- Cache offline (30 min; fallback de até 7 dias) com selo "dados salvos"; refresh a cada 30 min e ao voltar do background
- Geolocalização no aparelho (permissão COARSE): detecta a cidade coberta mais próxima, sem chamadas externas
- Navegação inferior com badge de alertas ativos · Ícones de app na identidade ClimaSul (Android, adaptive, iOS e Web)

## Stack

Flutter 3.50 · Dart 3.14 · Material 3 (`material_ui`) · Riverpod ·
flutter_map · fl_chart · http · shared_preferences · share_plus · intl ·
geolocator · fontes empacotadas (Poppins + Inter, SIL OFL)

## Estrutura

```
lib/
├── main.dart                  # bootstrap (intl pt-BR, ProviderScope)
├── data/cities.dart           # 138 cidades (GERADO por tool/generate_cities.py)
├── data/ibge_codes.dart       # geocodes IBGE das 138 cidades (GERADO)
├── models/weather.dart        # CurrentWeather, HourPoint, DailyBrief, AirQuality…
├── services/
│   ├── open_meteo_service.dart    # Open-Meteo forecast + air + panorama regional em blocos de 50
│   ├── inmet_official_service.dart# avisos oficiais INMET (RS+SC+PR) — radarmeteorologico.com.br
│   ├── alerts_engine.dart         # motor de alertas automáticos (limiares documentados)
│   ├── rainviewer_service.dart    # quadros de radar (RainViewer)
│   ├── location_service.dart      # GPS (permissão aproximada, timeout, outcomes tipados)
│   └── cache_store.dart           # cache em SharedPreferences
├── state/providers.dart       # Riverpod: cidade, favoritas, bundle, região, alertas INMET, GPS
├── screens/                   # home, radar, alertas, cidades, mais, root (navegação c/ badge)
├── widgets/                   # wordmark/logo, hero, gráficos, arco do sol, AQI, sheets…
└── theme/app_theme.dart       # paleta ClimaSul, SkyBackground, GlassCard
tool/generate_cities.py        # regenera cities.dart/ibge_codes.dart (IBGE + Open-Meteo Geocoding)
test/                          # 43 testes
```

## Fontes de dados e licenças

- **Open-Meteo** — previsão e qualidade do ar (CC BY 4.0, exige atribuição). Uso comercial em alto volume requer plano próprio: <https://open-meteo.com/en/terms>
- **INMET — avisos oficiais** — Instituto Nacional de Meteorologia (inmet.gov.br). Neste app, consumidos em JSON via <https://radarmeteorologico.com.br/> (redistribuição com atribuição obrigatória). Caminho oficial futuro: [WIS2/CAP](https://wis2bra.inmet.gov.br). **Avisos do INMET prevalecem** sobre a previsão automática.
- **RainViewer** — radar global (uso pessoal gratuito com atribuição): <https://www.rainviewer.com>
- **Esri · Maxar · Earthstar Geographics** — mapa-base escuro (uso livre com atribuição)
- **© OpenStreetMap contributors** — referência de coordenadas das cidades legadas
- **IBGE — Serviços de Dados** — estimativas de população (SIDRA) e códigos IBGE (cruzamento com geocodes INMET)
- **Open-Meteo Geocoding API** — coordenadas dos municípios selecionados
- Alertas automáticos **não são oficiais**; em emergência ligue **199** (Defesa Civil) ou **190**. Siga sempre INMET e Defesa Civil.

## Testes

```bash
flutter test          # 43 testes
flutter analyze       # sem issues
flutter build web --release --no-wasm-dry-run
flutter build apk --release --split-per-abi
```
