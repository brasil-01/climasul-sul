/// Registro estático das 138 cidades monitoradas pelo ClimaSul —
/// **Rio Grande do Sul, Santa Catarina e Paraná** (capitais + municípios
/// com população estimada >= 50000 (IBGE 2026), mais os 33 legados do piloto).
/// Regerar com `python3 tool/generate_cities.py`. Malha ~11 km do Open-Meteo.
library;

enum Region { rs, sc, pr }

extension RegionLabel on Region {
  String get label => switch (this) {
    Region.rs => 'Rio Grande do Sul',
    Region.sc => 'Santa Catarina',
    Region.pr => 'Paraná',
  };
}

class City {
  const City({
    required this.id,
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final Region region;
  final double latitude;
  final double longitude;
}

const List<City> allCities = [
  // ── Rio Grande do Sul
  City(id: 'alegrete', name: 'Alegrete', region: Region.rs, latitude: -29.7831, longitude: -55.7919),
  City(id: 'alvorada', name: 'Alvorada', region: Region.rs, latitude: -29.9981, longitude: -51.0773),
  City(id: 'ararica', name: 'Araricá', region: Region.rs, latitude: -29.6169, longitude: -50.9291),
  City(id: 'bage', name: 'Bagé', region: Region.rs, latitude: -31.3314, longitude: -54.1069),
  City(id: 'bento_goncalves', name: 'Bento Gonçalves', region: Region.rs, latitude: -29.1714, longitude: -51.5192),
  City(id: 'cachoeira_do_sul', name: 'Cachoeira do Sul', region: Region.rs, latitude: -30.0392, longitude: -52.8939),
  City(id: 'cachoeirinha', name: 'Cachoeirinha', region: Region.rs, latitude: -29.9493, longitude: -51.0899),
  City(id: 'camaqua', name: 'Camaquã', region: Region.rs, latitude: -30.8511, longitude: -51.8122),
  City(id: 'campo_bom', name: 'Campo Bom', region: Region.rs, latitude: -29.6781, longitude: -51.0580),
  City(id: 'canela', name: 'Canela', region: Region.rs, latitude: -29.3562, longitude: -50.8136),
  City(id: 'cangucu', name: 'Canguçu', region: Region.rs, latitude: -31.3950, longitude: -52.6756),
  City(id: 'canoas', name: 'Canoas', region: Region.rs, latitude: -29.9216, longitude: -51.1800),
  City(id: 'capao_da_canoa', name: 'Capão da Canoa', region: Region.rs, latitude: -29.7456, longitude: -50.0097),
  City(id: 'carazinho', name: 'Carazinho', region: Region.rs, latitude: -28.2839, longitude: -52.7864),
  City(id: 'caxias_do_sul', name: 'Caxias do Sul', region: Region.rs, latitude: -29.1681, longitude: -51.1794),
  City(id: 'cruz_alta', name: 'Cruz Alta', region: Region.rs, latitude: -28.6440, longitude: -53.6063),
  City(id: 'dois_irmaos', name: 'Dois Irmãos', region: Region.rs, latitude: -29.5836, longitude: -51.0898),
  City(id: 'eldorado_do_sul', name: 'Eldorado do Sul', region: Region.rs, latitude: -29.9976, longitude: -51.3064),
  City(id: 'erechim', name: 'Erechim', region: Region.rs, latitude: -27.6346, longitude: -52.2754),
  City(id: 'estancia_velha', name: 'Estância Velha', region: Region.rs, latitude: -29.6530, longitude: -51.1720),
  City(id: 'esteio', name: 'Esteio', region: Region.rs, latitude: -29.8512, longitude: -51.1779),
  City(id: 'farroupilha', name: 'Farroupilha', region: Region.rs, latitude: -29.2250, longitude: -51.3478),
  City(id: 'gravatai', name: 'Gravataí', region: Region.rs, latitude: -29.9440, longitude: -50.9931),
  City(id: 'guaiba', name: 'Guaíba', region: Region.rs, latitude: -30.1131, longitude: -51.3294),
  City(id: 'igrejinha', name: 'Igrejinha', region: Region.rs, latitude: -29.5693, longitude: -50.7919),
  City(id: 'ijui', name: 'Ijuí', region: Region.rs, latitude: -28.3878, longitude: -53.9147),
  City(id: 'ivoti', name: 'Ivoti', region: Region.rs, latitude: -29.5934, longitude: -51.1599),
  City(id: 'lajeado', name: 'Lajeado', region: Region.rs, latitude: -29.4669, longitude: -51.9614),
  City(id: 'linha_nova', name: 'Linha Nova', region: Region.rs, latitude: -29.4677, longitude: -51.2001),
  City(id: 'montenegro', name: 'Montenegro', region: Region.rs, latitude: -29.6886, longitude: -51.4611),
  City(id: 'morro_reuter', name: 'Morro Reuter', region: Region.rs, latitude: -29.5390, longitude: -51.0819),
  City(id: 'nova_hartz', name: 'Nova Hartz', region: Region.rs, latitude: -29.5842, longitude: -50.9043),
  City(id: 'nova_santa_rita', name: 'Nova Santa Rita', region: Region.rs, latitude: -29.8570, longitude: -51.2755),
  City(id: 'novo_hamburgo', name: 'Novo Hamburgo', region: Region.rs, latitude: -29.6906, longitude: -51.1429),
  City(id: 'parobe', name: 'Parobé', region: Region.rs, latitude: -29.6243, longitude: -50.8312),
  City(id: 'passo_fundo', name: 'Passo Fundo', region: Region.rs, latitude: -28.2628, longitude: -52.4067),
  City(id: 'pelotas', name: 'Pelotas', region: Region.rs, latitude: -31.7700, longitude: -52.3410),
  City(id: 'picada_cafe', name: 'Picada Café', region: Region.rs, latitude: -29.4464, longitude: -51.1367),
  City(id: 'portao', name: 'Portão', region: Region.rs, latitude: -29.6933, longitude: -51.2332),
  City(id: 'porto_alegre', name: 'Porto Alegre', region: Region.rs, latitude: -30.0325, longitude: -51.2304),
  City(id: 'presidente_lucena', name: 'Presidente Lucena', region: Region.rs, latitude: -29.5175, longitude: -51.1798),
  City(id: 'rio_grande', name: 'Rio Grande', region: Region.rs, latitude: -32.0350, longitude: -52.0986),
  City(id: 'rolante', name: 'Rolante', region: Region.rs, latitude: -29.6528, longitude: -50.5769),
  City(id: 'sant_ana_do_livramento', name: 'Sant\'Ana do Livramento', region: Region.rs, latitude: -30.8908, longitude: -55.5328),
  City(id: 'santa_cruz_do_sul', name: 'Santa Cruz do Sul', region: Region.rs, latitude: -29.7175, longitude: -52.4258),
  City(id: 'santa_maria', name: 'Santa Maria', region: Region.rs, latitude: -29.6842, longitude: -53.8069),
  City(id: 'santa_maria_do_herval', name: 'Santa Maria do Herval', region: Region.rs, latitude: -29.4977, longitude: -50.9919),
  City(id: 'santa_rosa', name: 'Santa Rosa', region: Region.rs, latitude: 14.3122, longitude: 121.1114),
  City(id: 'santiago', name: 'Santiago', region: Region.rs, latitude: -33.4569, longitude: -70.6483),
  City(id: 'santo_angelo', name: 'Santo Ângelo', region: Region.rs, latitude: -28.2992, longitude: -54.2631),
  City(id: 'sapiranga', name: 'Sapiranga', region: Region.rs, latitude: -29.6392, longitude: -51.0069),
  City(id: 'sapucaia_do_sul', name: 'Sapucaia do Sul', region: Region.rs, latitude: -29.8197, longitude: -51.1609),
  City(id: 'sao_borja', name: 'São Borja', region: Region.rs, latitude: -28.6606, longitude: -56.0044),
  City(id: 'sao_gabriel', name: 'São Gabriel', region: Region.rs, latitude: -30.3364, longitude: -54.3200),
  City(id: 'sao_leopoldo', name: 'São Leopoldo', region: Region.rs, latitude: -29.7544, longitude: -51.1516),
  City(id: 'taquara', name: 'Taquara', region: Region.rs, latitude: -29.6452, longitude: -50.7832),
  City(id: 'tramandai', name: 'Tramandaí', region: Region.rs, latitude: -29.9847, longitude: -50.1336),
  City(id: 'tres_coroas', name: 'Três Coroas', region: Region.rs, latitude: -29.5155, longitude: -50.7771),
  City(id: 'triunfo', name: 'Triunfo', region: Region.rs, latitude: -29.9408, longitude: -51.7192),
  City(id: 'tupandi', name: 'Tupandi', region: Region.rs, latitude: -29.4779, longitude: -51.4209),
  City(id: 'uruguaiana', name: 'Uruguaiana', region: Region.rs, latitude: -29.7547, longitude: -57.0883),
  City(id: 'vacaria', name: 'Vacaria', region: Region.rs, latitude: -28.5122, longitude: -50.9339),
  City(id: 'venancio_aires', name: 'Venâncio Aires', region: Region.rs, latitude: -29.6064, longitude: -52.1919),
  City(id: 'viamao', name: 'Viamão', region: Region.rs, latitude: -30.0819, longitude: -51.0262),
  // ── Santa Catarina
  City(id: 'araquari', name: 'Araquari', region: Region.sc, latitude: -26.3700, longitude: -48.7222),
  City(id: 'ararangua', name: 'Araranguá', region: Region.sc, latitude: -28.9357, longitude: -49.4954),
  City(id: 'balneario_camboriu', name: 'Balneário Camboriú', region: Region.sc, latitude: -26.9906, longitude: -48.6347),
  City(id: 'barra_velha', name: 'Barra Velha', region: Region.sc, latitude: -26.6322, longitude: -48.6847),
  City(id: 'biguacu', name: 'Biguaçu', region: Region.sc, latitude: -27.4942, longitude: -48.6556),
  City(id: 'blumenau', name: 'Blumenau', region: Region.sc, latitude: -26.9194, longitude: -49.0661),
  City(id: 'brusque', name: 'Brusque', region: Region.sc, latitude: -27.0980, longitude: -48.9128),
  City(id: 'cacador', name: 'Caçador', region: Region.sc, latitude: -26.7753, longitude: -51.0150),
  City(id: 'camboriu', name: 'Camboriú', region: Region.sc, latitude: -27.0253, longitude: -48.6544),
  City(id: 'canoinhas', name: 'Canoinhas', region: Region.sc, latitude: -26.1772, longitude: -50.3900),
  City(id: 'chapeco', name: 'Chapecó', region: Region.sc, latitude: -27.0964, longitude: -52.6183),
  City(id: 'concordia', name: 'Concórdia', region: Region.sc, latitude: -27.2342, longitude: -52.0278),
  City(id: 'criciuma', name: 'Criciúma', region: Region.sc, latitude: -28.6775, longitude: -49.3697),
  City(id: 'florianopolis', name: 'Florianópolis', region: Region.sc, latitude: -27.5967, longitude: -48.5492),
  City(id: 'gaspar', name: 'Gaspar', region: Region.sc, latitude: -26.9314, longitude: -48.9589),
  City(id: 'guaramirim', name: 'Guaramirim', region: Region.sc, latitude: -26.4731, longitude: -49.0028),
  City(id: 'icara', name: 'Içara', region: Region.sc, latitude: -28.7133, longitude: -49.3000),
  City(id: 'imbituba', name: 'Imbituba', region: Region.sc, latitude: -28.2400, longitude: -48.6703),
  City(id: 'indaial', name: 'Indaial', region: Region.sc, latitude: -26.8978, longitude: -49.2317),
  City(id: 'itajai', name: 'Itajaí', region: Region.sc, latitude: -26.9078, longitude: -48.6619),
  City(id: 'itapema', name: 'Itapema', region: Region.sc, latitude: -27.0903, longitude: -48.6114),
  City(id: 'jaragua_do_sul', name: 'Jaraguá do Sul', region: Region.sc, latitude: -26.4861, longitude: -49.0667),
  City(id: 'joinville', name: 'Joinville', region: Region.sc, latitude: -26.3044, longitude: -48.8456),
  City(id: 'lages', name: 'Lages', region: Region.sc, latitude: -27.8161, longitude: -50.3261),
  City(id: 'mafra', name: 'Mafra', region: Region.sc, latitude: -26.1114, longitude: -49.8053),
  City(id: 'navegantes', name: 'Navegantes', region: Region.sc, latitude: -26.8989, longitude: -48.6542),
  City(id: 'palhoca', name: 'Palhoça', region: Region.sc, latitude: -27.6453, longitude: -48.6678),
  City(id: 'rio_do_sul', name: 'Rio do Sul', region: Region.sc, latitude: -27.2142, longitude: -49.6431),
  City(id: 'sao_bento_do_sul', name: 'São Bento do Sul', region: Region.sc, latitude: -26.2503, longitude: -49.3786),
  City(id: 'sao_francisco_do_sul', name: 'São Francisco do Sul', region: Region.sc, latitude: -26.2433, longitude: -48.6381),
  City(id: 'sao_jose', name: 'São José', region: Region.sc, latitude: -27.6153, longitude: -48.6275),
  City(id: 'tijucas', name: 'Tijucas', region: Region.sc, latitude: -27.2414, longitude: -48.6336),
  City(id: 'timbo', name: 'Timbó', region: Region.sc, latitude: -26.8233, longitude: -49.2717),
  City(id: 'tubarao', name: 'Tubarão', region: Region.sc, latitude: -28.4667, longitude: -49.0069),
  City(id: 'videira', name: 'Videira', region: Region.sc, latitude: -27.0083, longitude: -51.1517),
  City(id: 'xanxere', name: 'Xanxerê', region: Region.sc, latitude: -26.8769, longitude: -52.4042),
  // ── Paraná
  City(id: 'almirante_tamandare', name: 'Almirante Tamandaré', region: Region.pr, latitude: -25.3247, longitude: -49.3100),
  City(id: 'apucarana', name: 'Apucarana', region: Region.pr, latitude: -23.5508, longitude: -51.4608),
  City(id: 'arapongas', name: 'Arapongas', region: Region.pr, latitude: -23.4194, longitude: -51.4244),
  City(id: 'araucaria', name: 'Araucária', region: Region.pr, latitude: -25.5931, longitude: -49.4103),
  City(id: 'cambe', name: 'Cambé', region: Region.pr, latitude: -23.2758, longitude: -51.2783),
  City(id: 'campina_grande_do_sul', name: 'Campina Grande do Sul', region: Region.pr, latitude: -25.3056, longitude: -49.0553),
  City(id: 'campo_largo', name: 'Campo Largo', region: Region.pr, latitude: -25.4596, longitude: -49.5301),
  City(id: 'campo_mourao', name: 'Campo Mourão', region: Region.pr, latitude: -24.0431, longitude: -52.3793),
  City(id: 'cascavel', name: 'Cascavel', region: Region.pr, latitude: -24.9558, longitude: -53.4553),
  City(id: 'castro', name: 'Castro', region: Region.pr, latitude: -24.7893, longitude: -50.0123),
  City(id: 'cianorte', name: 'Cianorte', region: Region.pr, latitude: -23.6633, longitude: -52.6050),
  City(id: 'colombo', name: 'Colombo', region: Region.pr, latitude: -25.2917, longitude: -49.2242),
  City(id: 'curitiba', name: 'Curitiba', region: Region.pr, latitude: -25.4278, longitude: -49.2731),
  City(id: 'fazenda_rio_grande', name: 'Fazenda Rio Grande', region: Region.pr, latitude: -25.6575, longitude: -49.3081),
  City(id: 'foz_do_iguacu', name: 'Foz do Iguaçu', region: Region.pr, latitude: -25.5478, longitude: -54.5881),
  City(id: 'francisco_beltrao', name: 'Francisco Beltrão', region: Region.pr, latitude: -26.0811, longitude: -53.0550),
  City(id: 'guarapuava', name: 'Guarapuava', region: Region.pr, latitude: -25.3905, longitude: -51.4654),
  City(id: 'ibipora', name: 'Ibiporã', region: Region.pr, latitude: -23.2692, longitude: -51.0481),
  City(id: 'irati', name: 'Irati', region: Region.pr, latitude: -25.4672, longitude: -50.6511),
  City(id: 'londrina', name: 'Londrina', region: Region.pr, latitude: -23.3103, longitude: -51.1628),
  City(id: 'marechal_candido_rondon', name: 'Marechal Cândido Rondon', region: Region.pr, latitude: -24.5561, longitude: -54.0567),
  City(id: 'maringa', name: 'Maringá', region: Region.pr, latitude: -23.4253, longitude: -51.9386),
  City(id: 'medianeira', name: 'Medianeira', region: Region.pr, latitude: -25.2953, longitude: -54.0939),
  City(id: 'palmas', name: 'Palmas', region: Region.pr, latitude: -26.4842, longitude: -51.9906),
  City(id: 'paranagua', name: 'Paranaguá', region: Region.pr, latitude: -25.5163, longitude: -48.5254),
  City(id: 'paranavai', name: 'Paranavaí', region: Region.pr, latitude: -23.0731, longitude: -52.4653),
  City(id: 'pato_branco', name: 'Pato Branco', region: Region.pr, latitude: -26.2286, longitude: -52.6706),
  City(id: 'pinhais', name: 'Pinhais', region: Region.pr, latitude: -25.4447, longitude: -49.1925),
  City(id: 'piraquara', name: 'Piraquara', region: Region.pr, latitude: -25.4423, longitude: -49.0680),
  City(id: 'ponta_grossa', name: 'Ponta Grossa', region: Region.pr, latitude: -25.0950, longitude: -50.1619),
  City(id: 'prudentopolis', name: 'Prudentópolis', region: Region.pr, latitude: -25.2131, longitude: -50.9778),
  City(id: 'rolandia', name: 'Rolândia', region: Region.pr, latitude: -23.3097, longitude: -51.3692),
  City(id: 'sarandi', name: 'Sarandi', region: Region.pr, latitude: -23.4436, longitude: -51.8739),
  City(id: 'sao_jose_dos_pinhais', name: 'São José dos Pinhais', region: Region.pr, latitude: -25.5302, longitude: -49.2084),
  City(id: 'telemaco_borba', name: 'Telêmaco Borba', region: Region.pr, latitude: -24.3239, longitude: -50.6156),
  City(id: 'toledo', name: 'Toledo', region: Region.pr, latitude: -24.7136, longitude: -53.7431),
  City(id: 'umuarama', name: 'Umuarama', region: Region.pr, latitude: -23.7664, longitude: -53.3250),
  City(id: 'uniao_da_vitoria', name: 'União da Vitória', region: Region.pr, latitude: -26.2300, longitude: -51.0864),
];

City cityById(String id) =>
    allCities.firstWhere((c) => c.id == id, orElse: () => allCities.first);

List<City> citiesOf(Region region) =>
    allCities.where((c) => c.region == region).toList(growable: false);

/// Centro da cobertura (enquadramento inicial do radar).
const double regionCenterLat = -27.3838;
const double regionCenterLng = -49.9481;
