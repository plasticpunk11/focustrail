/// 路线封面照片的作者与许可信息（CC 授权素材需保留署名）。
class RouteCoverCredit {
  const RouteCoverCredit({
    required this.author,
    required this.license,
    required this.source,
    this.sourceUrl,
  });

  final String author;
  final String license;
  final String source;
  final String? sourceUrl;

  String get summary => '$author · $license · $source';

  /// 页面署名行展示用：CC BY* 等要求保留作者署名的许可显示完整信息；
  /// Pexels / CC0 / Public Domain 等不要求作者署名的只列来源（一行）。
  String get displaySummary => license.startsWith('CC BY') ? summary : source;
}

/// routeId → 封面照片署名。
const Map<String, RouteCoverCredit>
routeCoverCredits = <String, RouteCoverCredit>{
  'wugongshan-classic': RouteCoverCredit(
    author: 'Huangdan2060',
    license: 'CC0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Wugong_Mountains,_17_June_2018,_Picture1.jpg',
  ),
  'xiangshan-loop': RouteCoverCredit(
    author: 'Yinan Chen',
    license: 'Public Domain',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Gfp-beijing-hills-near-beijing.jpg',
  ),
  'fuji-yoshida': RouteCoverCredit(
    author: 'Photos of Japan',
    license: 'CC0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Mt._Fuji_Yoshida_Trail_Jun_21_621am.jpg',
  ),
  'camino-sarria': RouteCoverCredit(
    author: 'tunante80',
    license: 'Public Domain',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:O_m%C3%A1xico_Cami%C3%B1o_Xacobeo_(18703502189).jpg',
  ),
  'yubeng-trek': RouteCoverCredit(
    author: 'kimbridges',
    license: 'CC BY-SA 3.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Approaching_Yubeng_through_the_Rhododendrons_-_panoramio.jpg',
  ),
  'kailash-kora': RouteCoverCredit(
    author: 'Amitbalani',
    license: 'CC0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Mount_Kailash_with_coulds.jpg',
  ),
  'everest-ebc': RouteCoverCredit(
    author: 'Vyacheslav Argenberg',
    license: 'CC BY 4.0',
    source: 'Wikimedia Commons',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Everest,_Himalayas.jpg',
  ),
  'tour-du-mont-blanc': RouteCoverCredit(
    author: 'Yann Forget',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Mont-Blanc,_Mont_Tondu,_Aiguille_des_Glaciers.jpg',
  ),
  'alta-via-1': RouteCoverCredit(
    author: 'Jörg Blobelt',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:20050829015DR_Braies_(I)_Pragser_Wildsee,_Lago_di_Braies.jpg',
  ),
  'bryce-queens-garden': RouteCoverCredit(
    author: 'Fabio Achilli',
    license: 'CC BY 2.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Queens_Garden_Trail,_Bryce_Canyon_(21416227721).jpg',
  ),
  'camino-frances': RouteCoverCredit(
    author: 'dlovins99',
    license: 'CC0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Yellow_arrow_pointing_to_Camino_de_Santiago_2023-08-04_10.14.59_(53112028924).jpg',
  ),
  'cinque-terre': RouteCoverCredit(
    author: 'Timothy A. Gonsalves',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Trail_586_Vineyards_Volastra_Hikers_Cinque_Terre_Sep23_R16_07500.jpg',
  ),
  'great-ocean-walk': RouteCoverCredit(
    author: 'Sourabh.biswas003',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:PXL_20241002_064304134.MP_Twelve_Apostles_at_Sunset_Victoria,_Australia_Great_Ocean_Road_Trip_07.jpg',
  ),
  'huangshan': RouteCoverCredit(
    author: '颐园居', // i18n-ignore: 摄影作者署名（专名）
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Huangshan_mist_20141109.jpg',
  ),
  'inca-trail': RouteCoverCredit(
    author: 'Gedankenstuecke',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Sacrificial_Rock_when_walking_from_Inca_Trail_to_Machu_Picchu.jpg',
  ),
  'kalalau-trail': RouteCoverCredit(
    author: 'dronepicr',
    license: 'CC BY 2.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Na_Pali_Coast_waterfall_Kauai,_Hawaii_(44461067420).jpg',
  ),
  'kilimanjaro-machame': RouteCoverCredit(
    author: 'Altezzatravel',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Climbers_Barranco_Wall_Kilimanjaro_Tanzania.jpg',
  ),
  'kumano-nakahechi': RouteCoverCredit(
    author: 'Nekosuki',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Kumano_Kodo_pilgrimage_route_Nakahechi_From_Gyuba-Dojiguchi_To_Chikatsuyu_World_heritage_熊野古道_中辺路_牛馬童子口～近露28.JPG', // i18n-ignore: 原始文件 URL
  ),
  'larapinta-trail': RouteCoverCredit(
    author: 'Kattastroffee1976',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:West_Macdonnell_Ranges_Larapinta_Trail_section_4.jpg',
  ),
  'laugavegur': RouteCoverCredit(
    author: 'Michael Hacker',
    license: 'CC0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:On_the_Laugavegur_Trek_-_Iceland_(Unsplash).jpg',
  ),
  'mist-trail': RouteCoverCredit(
    author: 'Diliff',
    license: 'CC BY-SA 3.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Vernal_Fall,_Yosemite_NP,_CA,_US_-_Diliff.jpg',
  ),
  'mount-toubkal': RouteCoverCredit(
    author: 'Ismael zniber',
    license: 'CC BY 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Vue_depuis_le_sommet_du_Mont_Toubkal_en_été_2022.jpg',
  ),
  'nakasendo': RouteCoverCredit(
    author: 'DimiTalen',
    license: 'CC0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Nakasendō_between_Magome-juku_and_Tsumago-juku,_Nagiso,_2016.jpg',
  ),
  'overland-track': RouteCoverCredit(
    author: 'Davidjones2758',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:The_Overland_Track.jpg',
  ),
  'santa-cruz-trek': RouteCoverCredit(
    author: 'Frank R 1981',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Alpamayo_12.jpg',
  ),
  'south-kaibab': RouteCoverCredit(
    author: 'P. Hughes',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Grand_Canyon_-_South_Kaibab_Trail.jpg',
  ),
  'table-mountain': RouteCoverCredit(
    author: 'Matti Blume',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Table_Mountain,_Cape_Town_(P1050264).jpg',
  ),
  'tiger-leaping-gorge': RouteCoverCredit(
    author: 'CEphoto, Uwe Aranas',
    license: 'CC BY-SA 3.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Yunnan_China_Tiger-Leaping-Gorge-11.jpg',
  ),
  'tre-cime': RouteCoverCredit(
    author: 'Llorenzi',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Tre_Cime_di_Lavaredo_dal_lato.JPG',
  ),
  'w-trek': RouteCoverCredit(
    author: 'Thomas Fuhrmann',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Towers_of_Paine_-_Torres_del_Paine_National_Park_13.jpg',
  ),
  'west-highland-way': RouteCoverCredit(
    author: 'Chris Heaton',
    license: 'CC BY-SA 2.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:West_Highland_Way_at_Dumgoyne_-_geograph.org.uk_-_3984337.jpg',
  ),
  'zion-narrows': RouteCoverCredit(
    author: 'Trougnouf',
    license: 'CC BY 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Zion_National_Park,_the_Narrows.jpg',
  ),
  'fitz-roy': RouteCoverCredit(
    author: 'Prissantenbär',
    license: 'Public domain',
    source: 'Wikimedia Commons',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Fitz_Roy_1.jpg',
  ),
  'milford-track': RouteCoverCredit(
    author: 'David Broad',
    license: 'CC BY 3.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Clinton_Valley_Track_on_Milford_Track,_New_Zealand_-_panoramio.jpg',
  ),
  'tongariro-crossing': RouteCoverCredit(
    author: 'Markrosenrosen',
    license: 'CC BY-SA 3.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Emerald_lakes_on_Tongariro_Alpine_Crossing.jpg',
  ),
  'maclehose-sec2': RouteCoverCredit(
    author: 'WFan',
    license: 'CC BY-SA 3.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:20190604_Maclehose_trail_sai_wan.jpg',
  ),
  'yushan-main-peak': RouteCoverCredit(
    author: 'Huang Chung Yu',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Yushan_main_east_peak%2BHuang_Chung_Yu%E9%BB%83%E4%B8%AD%E4%BD%91%2B9030.png',
  ),
  'jeju-olle-7': RouteCoverCredit(
    author: 'Sohyeon Bak',
    license: 'CC BY-SA 3.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Suwol_Peak_Geo_Park_1.jpg',
  ),
  'rinjani-sembalun': RouteCoverCredit(
    author: 'Suryanata budi',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:KAGAGAHAN_RIJANI.jpg',
  ),
  'huayhuash-circuit': RouteCoverCredit(
    author: 'Walter Beteta Pacheco',
    license: 'CC BY 3.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Cordillera_Huayhuash_02359.JPG',
  ),
  'routeburn-track': RouteCoverCredit(
    author: 'ShakyIsles',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Lake_Harris_and_Mount_Xenicus_2.jpg',
  ),
  'madeira-pr1': RouteCoverCredit(
    author: 'Luis Miguel Bugallo Sánchez (Lmbuga)',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:2016._Pico_Ruivo._Madeira._Portugal_%2716.jpg',
  ),
  'samaria-gorge': RouteCoverCredit(
    author: 'Lapplaender',
    license: 'CC BY-SA 3.0 de',
    source: 'Wikimedia Commons',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Samaria_Gorge_09.jpg',
  ),
  'fimmvorduhals': RouteCoverCredit(
    author: 'Chmee2/Valtameri',
    license: 'CC BY 3.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Fimmv%C3%B6r%C3%B0uh%C3%A1ls_(9).jpg',
  ),
  'drakensberg-traverse': RouteCoverCredit(
    author: 'Juniper339',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Tugela_falls.jpg',
  ),
  'kepler-track': RouteCoverCredit(
    author: 'Nomad Tales',
    license: 'CC BY 2.1 au',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Kepler_track_alpine_ridgeline.jpg',
  ),
  'rockwall-trail': RouteCoverCredit(
    author: 'Benfwilliamson',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Floe_Lake,_British_Columbia,_Canada.jpg',
  ),
  'west-coast-trail': RouteCoverCredit(
    author: 'Paxson Woelber',
    license: 'CC BY 2.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:A_quaint_sunset._West_Coast_Trail,_Vancouver_Island,_BC,_Canada_(6404595293).jpg',
  ),
  'skyline-jasper': RouteCoverCredit(
    author: 'Benfwilliamson',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Skyline_Trail,_Jasper.jpg',
  ),
  'cascade-pass': RouteCoverCredit(
    author: 'Jeffhollett',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Cascade_Pass_Trail_at_North_Cascades_in_Washington_18.jpg',
  ),
  'angels-landing': RouteCoverCredit(
    author: 'Óðinn',
    license: 'CC BY-SA 2.5 ca',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Angels_Landing_-_Zion_Canyon.jpg',
  ),
  'sentiero-dei': RouteCoverCredit(
    author: 'Stiflele',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Il_Sentiero_degli_dei.jpg',
  ),
  'quiraing': RouteCoverCredit(
    author: 'Colin',
    license: 'CC BY-SA 4.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:North_over_the_Quiraing,_Isle_of_Skye.jpg',
  ),
  'hadrians-wall': RouteCoverCredit(
    author: 'Steven Fruitsmaak',
    license: 'Public domain',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Hadrian%27s_Wall_west_of_Housesteads_3.jpg',
  ),
  'kings-canyon': RouteCoverCredit(
    author: 'Zoharby',
    license: 'CC BY-SA 3.0',
    source: 'Wikimedia Commons',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Kings_Canyon_NT_view.jpg',
  ),
};
