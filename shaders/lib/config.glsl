#define YDREAM_SHADERS

#define ENTITY_SMALLGRASS     10031.0
#define ENTITY_LOWERGRASS     10175.0
#define ENTITY_UPPERGRASS     10176.0
#define ENTITY_SMALLENTS      10059.0
#define ENTITY_SMALLENTS_NW   10032.0
#define ENTITY_LEAVES         10018.0
#define ENTITY_VINES          10106.0
#define ENTITY_EMMISIVE       10089.0
#define ENTITY_S_EMMISIVE     10090.0
#define ENTITY_F_EMMISIVE     10213.0
#define ENTITY_NO_SHADOW_FIRE 10214.0
#define ENTITY_SNOW_LAYER 10215.0
#define ENTITY_NO_SHADOW_SMALL 10216.0
#define ENTITY_E_SOUL         10091.0
#define ENTITY_E_REDSTONE     10092.0
#define ENTITY_E_SEA          10093.0
#define ENTITY_E_OCHRE        10094.0
#define ENTITY_E_VERDANT      10095.0
#define ENTITY_E_PEARL        10096.0
#define ENTITY_E_VOID         10097.0
#define ENTITY_WATER          10008.0
#define ENTITY_PORTAL         10099.0
#define ENTITY_LAVA           10098.0
#define ENTITY_STAINED        10079.0
#define ENTITY_METAL          10400.0
#define ENTITY_SAND           10410.0
#define ENTITY_FABRIC         10440.0
#define ENTITY_ORE            10420.0
#define ENTITY_ORE_BRIGHT     10421.0
#define ENTITY_END_STONE      10450.0
#define ENTITY_END_PURPUR     10451.0
#define ENTITY_OBSIDIAN       10452.0
#define ENTITY_END_CHORUS     10453.0
#define ENTITY_END_FRAME      10454.0
#define ENTITY_NETHER_BASALT  10460.0
#define ENTITY_SOUL_SOIL      10461.0
#define ENTITY_NETHERRACK     10462.0
#define ENTITY_NETHER_MAGMA   10463.0

#define YDREAM_COLOR_STYLE 3 // [0 2 3 99]
#define YDREAM_QUALITY 3 // [0 1 2 3 4 5]

#define REAL_STARS 1                          // [0 1]
#define REAL_STAR_DENSITY 100                 // [50 100 150 200 300 400 500]
#define REAL_STAR_TWINKLE 0.4                 // [0.0 0.15 0.3 0.45 0.6 0.75 0.9 1.0]
#define REAL_CONSTELLATION_COUNT 4            // [2 3 4 5 6 8 10 12 15 20]
#define REAL_CONSTELLATION_BRIGHTNESS 1.0     // [0.5 0.75 1.0 1.25 1.5 2.0]

#define SKY_SATURATION 1.0 // [0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5]
#define SUN_GLOW 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0 2.5 3.0]
#define SUN_HALO 0 // [0 1 2]
#define TIME_TRANSITION 1 // [0 1]
#define TIME_TRANSITION_DURATION 1.0 // [0.4 0.7 1.0 1.5 2.5]
#define SUN_HALO_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define MOON_GLOW 1.0 // [0.0 0.5 1.0 1.5 2.0 3.0]
#define TWILIGHT_INTENSITY 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define SUN_STYLE 0 // [0 1 2]
#define SUN_SIZE 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define SUN_DISK_BRIGHTNESS 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5]
#define SUN_BLOOM 0.5 // [0.0 0.25 0.5 0.75 1.0 1.5]
#define SUNSET_GLOW 0.7 // [0.3 0.5 0.7 0.85 1.0 1.25]
#define HIGHLIGHT_ROLLOFF 0.6 // [0.0 0.3 0.6 0.9 1.2]
#define MOON_STYLE 0 // [0 1 2]
#define MOON_DISK_BRIGHTNESS 0.6 // [0.25 0.4 0.5 0.6 0.75 1.0 1.25 1.5]
#define STARS 2 // [2]
#define STAR_BRIGHTNESS 0.75 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define AURORA 0 // [0 1 2]
#define AURORA_INTENSITY 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define SHOOTING_STARS 0 // [0 1 2]
#define SHOOTING_AMOUNT 1 // [1 2 3 4 6]
#define SHOOTING_FREQUENCY 2.0 // [0.5 0.75 1.0 1.5 2.0 3.0 4.0]
#define SHOOTING_BRIGHTNESS 1.0 // [0.25 0.5 0.75 1.0 1.5 2.0 3.0]
#define SHOOTING_LENGTH 1.0 // [0.5 0.75 1.0 1.5 2.0 3.0]
#define SHOOTING_SPEED 1.0 // [0.5 0.75 1.0 1.5 2.0]
#define SHOOTING_COLOR 0 // [0 1 2 3 4 5 6 7 8]
#define SHOOTING_R 0.9 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define SHOOTING_G 0.9 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define SHOOTING_B 1.0 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]

#define CLOUD_TYPE 2 // [0 1 2 3 4 5]
// Modo de compatibilidade OPT-IN com Create: Atmospherics (aeronauticswinds).
// Desativa as nuvens volumetricas e as sombras de nuvem da shader (o mod tem o
// deck dele em Y=192, altura de nuvem vanilla) e ancora o fade de chuva na
// altitude do deck do mod, que ja alimenta rainStrength por regiao. Com o mod
// ausente a opcao desligada (padrao 0) nao muda nada; ligada sem o mod, apenas
// desliga as nuvens da shader.
#define ATMOSPHERICS_CLOUDS 0 // [0 1]
// Altura do centro da camada de nuvens por dimensão, em blocos (1 bloco ~ 1 m).
// Overworld: cúmulos 1 a 2 km (NASA/NOAA). Nether: 400 (padrão do pack). Marte: nuvens de gelo de água 20 a 40 km. Vênus: nuvens de ácido sulfúrico 45 a 70 km.
#define CLOUD_HEIGHT_OVERWORLD 400.0 // [200.0 300.0 400.0 600.0 800.0 1000.0 1250.0 1500.0 2000.0 2500.0 3000.0 4000.0 5000.0 6000.0]
#define CLOUD_HEIGHT_NETHER 400.0 // [100.0 150.0 200.0 300.0 400.0 500.0 600.0 800.0 1000.0]
#define CLOUD_HEIGHT_MARS 500.0 // [100.0 200.0 300.0 400.0 500.0 600.0 800.0 1000.0 1500.0 2000.0 3000.0 5000.0 10000.0 20000.0 30000.0 40000.0 50000.0 60000.0]
#define CLOUD_HEIGHT_VENUS 600.0 // [200.0 300.0 400.0 500.0 600.0 800.0 1000.0 1500.0 2000.0 3000.0 5000.0 10000.0 20000.0 30000.0 45000.0 50000.0 55000.0 57000.0 60000.0 65000.0 70000.0]
#define VANILLA_CLOUD_OPACITY 0.96 // [0.5 0.6 0.7 0.8 0.9 0.96 1.0]
#define VANILLA_CLOUD_SHADING 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5]
#define VANILLA_CLOUD_FADE 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define VANILLA_CLOUD_ROUNDNESS 0.0 // [0.0 0.2 0.4 0.6 0.8 1.0]
#define VANILLA_CLOUD_SOFTNESS 1.0 // [0.5 1.0 1.6 2.2 3.0]
#define VANILLA_CLOUD_CELL_SIZE 32.0 // [12.0 16.0 24.0 32.0 48.0 64.0]
#define VANILLA_CLOUD_BASE_Y (CLOUD_PLANE_CENTER - 208.4)
#define VANILLA_CLOUD_CELL_HEIGHT 4.0
#define VANILLA_CLOUD_DETAIL 1 // [0 1]

#define WATER_COLOR_PRESET 0 // [0 1 2 3 4 5]
#define UNDERWATER_BRIGHTNESS 1.0 // [0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5]
#define WATER_DEPTH_TINT 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5]
// Strength of the river flow detection on vanilla water. 0 disables the
// downstream motion entirely, 1 is the designed look.
#define WATER_FLOW_STRENGTH 0.75 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define SUN_REFLECTION 1 // [0 1]
#define SUN_GLINT_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define SUN_GLITTER 0 // [0 1 2]

#define GODRAYS 2 // [0 1 2]
#define GODRAY_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0 3.0]
#define GODRAY_BUILDUP 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define GODRAY_WARMTH 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define GODRAY_SPREAD 1.0 // [0.5 0.75 1.0 1.5 2.0]
#define GODRAY_SHARPNESS 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define PERFORMANCE_MODE 2 // [0 1 2 3]
#define PERF_CLOUDS 150 // [50 75 100 125 150 175 200 300 400 1000 3000 10000]
#define PERF_GODRAYS 100 // [50 75 100 125 150]
#define PERF_REFLECTIONS 100 // [25 35 50 65 75 85 100 125 150]
#define PERF_AO 100 // [50 75 100 125 150]
#define FOG_GOLDEN_TINT 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5 1.8]
#define AERIAL_PERSPECTIVE_DISTANCE 1.0 // [0.5 0.75 1.0 1.5 2.0 3.0]
#define ANTI_BANDING 1 // [0 1]
#define GROUND_FOG 0 // [0 1 2]
#define GROUND_FOG_DENSITY 1.0 // [0.25 0.5 0.75 1.0 1.5 2.0 3.0]
#define GROUND_FOG_HEIGHT 72 // [56 64 72 80 96 128 160]

#define TONEMAP 0 // [0 1 2 3]
#define GRADE_WARMTH 0.0 // [-1.0 -0.75 -0.5 -0.25 0.0 0.25 0.5 0.75 1.0]
#define GRADE_TINT 0.0 // [-1.0 -0.75 -0.5 -0.25 0.0 0.25 0.5 0.75 1.0]
#define GRADE_VIBRANCE 0.0 // [-0.5 -0.25 0.0 0.25 0.5 0.75 1.0]
#define VIGNETTE_MODE 0 // [0 1 2]
#define FILM_GRAIN 0 // [0 1 2]
#define FILM_GRAIN_STRENGTH 0.035 // [0.01 0.02 0.03 0.035 0.05 0.07 0.10]
#define LETTERBOX 0 // [0 1 2]
#define LETTERBOX_RATIO 2.35 // [1.85 2.0 2.2 2.35 2.39 2.76]
#define OUTLINES 0 // [0 1 2]
#define OUTLINE_STRENGTH 1.0 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define CEL_SHADING 0 // [0 1 2]
#define CEL_STRENGTH 0.6 // [0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define CEL_BANDS 5 // [3 4 5 6 8 10]
#define OUTLINE_THICKNESS 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0 2.5 3.0]
#define OUTLINE_DISTANCE 0.70 // [0.10 0.15 0.20 0.30 0.40 0.50 0.70 1.00]
#define OUTLINE_COLOR_R 0.05 // [0.0 0.05 0.1 0.15 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define OUTLINE_COLOR_G 0.05 // [0.0 0.05 0.1 0.15 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define OUTLINE_COLOR_B 0.08 // [0.0 0.05 0.08 0.1 0.15 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define BLOOM_RADIUS 0.08 // [0.03 0.05 0.08 0.10 0.13 0.16 0.20]
#define BLOOM_SATURATION 1.15 // [0.6 0.8 1.0 1.15 1.3 1.5 1.8]
#define BLOOM_WIDE 1.0 // [0.0 0.5 0.75 1.0 1.5 2.0]
#define FOG_SATURATION 1.12 // [0.6 0.8 1.0 1.12 1.3 1.5 1.8]
#define FOG_BRIGHTNESS 1.0 // [0.7 0.8 0.9 1.0 1.1 1.2 1.3]
#define GRADE_SHADOWS 0.0 // [-1.0 -0.75 -0.5 -0.25 0.0 0.25 0.5 0.75 1.0]
#define GRADE_HIGHLIGHTS 0.0 // [-1.0 -0.75 -0.5 -0.25 0.0 0.25 0.5 0.75 1.0]
#define GRADE_GAMMA 1.0 // [0.7 0.8 0.9 1.0 1.1 1.2 1.3]
#define GRADE_FADE 0.0 // [0.0 0.02 0.04 0.06 0.08 0.10 0.15]
#define COLOR_FILTER 0 // [0 1 2 3 4 5]
#define COLOR_FILTER_STRENGTH 0.7 // [0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define NEBULA_STRENGTH 1.0 // [0.0 0.5 0.75 1.0 1.5 2.0]
#define STAR_TWINKLE 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define HERO_STARS 1.0 // [0.0 0.5 1.0 1.5 2.0 3.0]
#define HERO_STAR_SIZE 1.0 // [0.5 0.75 1.0 1.5 2.0]
#define STAR_SPARKLE 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define CONSTELLATIONS 0.5 // [0.0 0.3 0.5 0.7 1.0 1.5 2.0]
#define NIGHT_SKY_COLOR 1 // [0 1 2 3 4]
#define NIGHT_SKY_GLOW 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define NIGHT_COLOR_RICHNESS 1.2 // [0.6 0.8 1.0 1.2 1.4 1.6]
#define MOON_SIZE 1.0 // [0.6 0.8 1.0 1.25 1.5 2.0]
#define MOON_TINT 0 // [0 1 2 3 4]
#define MOON_PHASE 0 // [0 1 2 3 4]
#define DAY_SKY_ENHANCE 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define WAVING_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.5 2.0 3.0]
#define WAVING_SPEED 1.0 // [0.25 0.5 0.75 1.0 1.5 2.0]

#define AMBIENT_STRENGTH 1.0 // [0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.6]
#define EMISSIVE_ORES 1 // [0 1]
#define ORE_GLOW_STRENGTH 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]

#define FOG_ACTIVE
// Mood do Nether: preset compilado de atmosfera. 0 = visual da v0.6;
// 1 = Soulfrost, 2 = Crimson Choir, 3 = Warped Veil.
#define NETHER_MOOD 0 // [0 1 2 3]
#define NETHER_MOOD_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0]
#define NETHER_FOG_DISTANCE 0 // [0 1]
#define NETHER_EMBERS 1 // [0 1]
#define NETHER_EMBERS_AMOUNT 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
// N1 Respiracao: ciclo de 180-300 s, ruido suave, nunca direcao/cor da luz.
#define NETHER_BREATH 1 // [0 1]
#define NETHER_BREATH_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5]
// N4 Ceu: 0 = aberto da v0.6 (com nuvens), 1 = Vazio de Brasas, 2 = teto.
#define NETHER_SKY_MODE 0 // [0 1 2]
#define NETHER_SKY_DEPTH 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define NETHER_OPEN_GLOW 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0]
// N10 Sigilos: P2, so no ceu aberto, desligado por padrao.
#define NETHER_SIGILS 0 // [0 1]
// N3 Camada media de cinzas (as brasas proximas usam NETHER_EMBERS_AMOUNT).
#define NETHER_ASH 1 // [0 1]
#define NETHER_ASH_DENSITY 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5]
// N5 Wisps de alma: P1, ancorados no emissivo azul visivel na tela.
#define NETHER_SOUL_WISPS 1 // [0 1]
// Nevoa de calor: fraca e amarelada, some de perto e aparece com a distancia.
// A mesma formula roda no chunk vanilla e no LOD, entao nao ha emenda no DH.
#define NETHER_HEAT_FOG 0.55 // [0.0 0.25 0.5 0.75 1.0]
// Nevoa de altura: densa e pesada baixo, fina e seca no alto. A mesma funcao
// roda no vanilla, no LOD do DH e no Voxy; 0 devolve a curva plana.
#define NETHER_HEIGHT_FOG 1 // [0 1]
// Lava: 1.0 = como vem da textura. Menor escurece, maior estoura.
#define NETHER_LAVA_BRIGHTNESS 0.60 // [0.35 0.45 0.60 0.75 0.90 1.0]
// Quanto a lava puxa para o amarelo em vez do vermelho puro.
#define NETHER_LAVA_YELLOW 0.60 // [0.0 0.25 0.45 0.60 0.75 0.90]
// Forca da luz que a lava joga (luz de bloco + luz colorida). 1.4 era o padrao
// antigo do Nether; abaixo disso a cena para de virar um mar vermelho.
#define NETHER_LAVA_LIGHT 0.75 // [0.35 0.50 0.60 0.75 0.90 1.00]
// N8 Materiais: pulso lento da lava/magma (0.85-1.15) e sheen de pedra-negra.
#define NETHER_LAVA_PULSE 1 // [0 1]
#define NETHER_MATERIAL_SHEEN 1 // [0 1]
// N2 Miragem termica: distorcao fraca perto de lava, desligavel por conforto.
#define NETHER_HEAT_SHIMMER 1 // [0 1]
#define NETHER_HEAT_SHIMMER_STRENGTH 0.30 // [0.0 0.15 0.25 0.35 0.5 0.75 1.0]
#define ACCESS_REDUCE_MOTION 0 // [0 1]
// Nether fechado: sem ceu (estrelas/brasas/brilho) e sem nuvens volumetricas.
// Tudo e cortado em tempo de compilacao, entao o custo cai de verdade.
#define NETHER_CLOSED 0 // [0 1]
#if defined NETHER && NETHER_CLOSED == 1
    #define NETHER_CLOSED_ACTIVE
#endif
#if defined NETHER && NETHER_SKY_MODE == 1
    #define NETHER_OPEN_SKY_ACTIVE
#elif defined NETHER && NETHER_SKY_MODE == 2
    #define NETHER_ROOFED_SKY_ACTIVE
#endif
// As nuvens volumetricas so pertencem ao ceu aberto de compatibilidade (0).
// Vazio de Brasas e teto nao podem mostrar nuvens do Overworld.
#if defined NETHER && NETHER_SKY_MODE == 0 && !defined NETHER_CLOSED_ACTIVE
    #define NETHER_COMPAT_CLOUDS
#endif
#define ACERCADE 0 // [0]
#define WAVING 1 // [0 1]
#define REFRACTION 1 // [0 1]
// Maximum screen-space displacement (normalised UV) that a refracted lookup may
// move away from the water pixel. A bigger jump samples scenery that is not
// actually behind the water -- notably Distant Horizons LOD planes near the
// horizon, which then seem to leak through the surface. 0.02 ~= 2% of the
// screen; raise it for stronger refraction, lower it if LOD still bleeds in.
#define WATER_REFRACTION_STRENGTH 100 // [0 25 50 75 100 125 150 175 200] Screen-space distortion strength
// #define DOF
#define DOF_STRENGTH 0.09 // [0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13]
#define AO 1 // [0 1]
#define SS_GI 0 // [0 1 2]
#define SS_DEBUG 0 // [0 1 2 3 4 5]
#define GI_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0 3.0]
#define GI_RADIUS 4.0 // [2.0 3.0 4.0 5.0 6.0 8.0]
// Luz global colorida (GI): emissores tingem o ambiente com a própria cor.
// Sempre ativa; difusão configurável na aba de Iluminação.
#define COLORED_LIGHT 1
#define COLORED_LIGHT_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define COLORED_LIGHT_RADIUS 8.0 // [4.0 6.0 8.0 10.0 12.0 16.0]
#define CLOUD_LIGHTING 0 // [0 1 2]
// MORTO (compatibilidade): nenhum shader lê CLOUD_TOWERS hoje; escondido da UI.
#define CLOUD_TOWERS 1 // [0 1]
// Segunda camada de nuvens (opcional, só em Alta+). Configuração manual própria,
// como as opções da nuvem normal. Desligada ou abaixo de Alta, nada muda.
#define CLOUD_UPPER_LAYER 1 // [0 1]
// Distância da base da camada superior acima de CLOUD_LOWER_TOP_Y (topo real
// da camada inferior), em fração da espessura da camada inferior.
#define CLOUD_UPPER_GAP 0.22 // [0.10 0.15 0.22 0.30 0.40 0.55]
// Espessura máxima da camada superior, em fração da espessura da inferior.
#define CLOUD_UPPER_THICKNESS 0.55 // [0.25 0.35 0.45 0.55 0.70 0.90]
// Espaçamento entre bancos da camada superior. Valores altos deixam mais lacunas.
#define CLOUD_UPPER_SPARSITY 1.0 // [0.6 0.7 0.8 0.9 1.0 1.15 1.3 1.45 1.6]
#define CLOUD_UPPER_DENSITY 1.0 // [0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4]
// MORTO (compatibilidade): a cor da camada superior usa CLOUD_BRIGHTNESS; escondido da UI.
#define CLOUD_UPPER_BRIGHTNESS 1.0 // [0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4]
// #define MOTION_BLUR
#define MOTION_BLUR_STRENGTH 1.0 // [0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0]
#define MOTION_BLUR_SAMPLES 4 // [3 4 5 6 7 8]

// ============================================================================
// SOMBRAS — todas as opções de sombra num bloco só.
// ============================================================================
#define SHADOW_CASTING
// Resolução e distância do shadow map; o preset de qualidade sai dos dois.
#define SHADOW_RESOLUTION 2048 // [512 768 1024 1536 2048 3072 4096]
#define SHADOW_DISTANCE 256 // [48 64 80 96 128 160 192 256 384 512]
// 0 = simples, 1 = suave, 2 = pixelizado (fixo no mundo).
#define SHADOW_FILTER 1 // [0 1 2]
#define SHADOW_BLUR 2.0 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 2.1 2.2 2.3 2.4 2.5 2.6 2.7 2.8 2.9 3.0]
#define SHADOW_BIAS 0.07 // [0.0 0.02 0.03 0.05 0.07 0.10 0.15 0.2 0.3]
#define PIXELATED_SHADOW_SCALE 128.0 // [32.0 48.0 64.0 96.0 128.0 192.0 256.0 384.0]
#define COLORED_SHADOW
#define NIGHT_SHADOWS 1 // [0 1 2]
// Sombra solar e luz de bloco deixam de competir: luz de bloco não fura a sombra.
#define SHADOW_BLOCKLIGHT_COUPLING 1 // [0 1]
#define PLAYER_SHADOW_FLOOR 0.05 // [0.0 0.02 0.05 0.08 0.10 0.15 0.20]
#define PLAYER_EF_BIAS 0.008 // [0.002 0.004 0.006 0.008 0.010 0.015 0.020]
#define CLOUD_GROUND_SHADOWS 100 // [0 25 50 75 100]

// Distant Horizons LOD: lê e escreve no mesmo shadow map (dhShadow.enabled).
#define DH_SHADOWS 1 // [0 1]
#define DH_SHADOW_NORMAL_BIAS 0.06 // [0.0 0.02 0.04 0.06 0.1 0.15 0.2 0.3]
#define DH_SHADOW_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0]
#define DH_CLOUD_SHADOWS 1 // [0 1]
#define DH_OCCLUDE_SUN_EFFECTS 1 // [0 1]
#define DH_SHADOW_DISTANCE 512 // [16 32 48 64 96 128 160 192 256 384 512 768 1024 1536 2048]

// Valores fora da faixa segura caem no padrão em vez de gerar shader inválido.
#if SHADOW_RESOLUTION < 256 || SHADOW_RESOLUTION > 8192
    #undef SHADOW_RESOLUTION
    #define SHADOW_RESOLUTION 2048
#endif
#if SHADOW_DISTANCE < 32 || SHADOW_DISTANCE > 512
    #undef SHADOW_DISTANCE
    #define SHADOW_DISTANCE 256
#endif
#if SHADOW_FILTER < 0 || SHADOW_FILTER > 2
    #undef SHADOW_FILTER
    #define SHADOW_FILTER 1
#endif
#if NIGHT_SHADOWS < 0 || NIGHT_SHADOWS > 2
    #undef NIGHT_SHADOWS
    #define NIGHT_SHADOWS 1
#endif
#if DH_SHADOW_DISTANCE < 16 || DH_SHADOW_DISTANCE > 2048
    #undef DH_SHADOW_DISTANCE
    #define DH_SHADOW_DISTANCE 512
#endif

// Preset derivado de resolução × distância (não exposto ao jogador).
#if SHADOW_RESOLUTION <= 768 || SHADOW_DISTANCE <= 64
    #define SHADOW_QUALITY 0
#elif SHADOW_RESOLUTION <= 1536 || SHADOW_DISTANCE <= 96
    #define SHADOW_QUALITY 1
#elif SHADOW_RESOLUTION <= 2560
    #define SHADOW_QUALITY 2
#elif SHADOW_RESOLUTION <= 3584 && SHADOW_DISTANCE <= 192
    #define SHADOW_QUALITY 3
#else
    #define SHADOW_QUALITY 4
#endif

#if SHADOW_QUALITY >= 3
    #define SHADOW_DIST 0.87
#elif SHADOW_QUALITY == 2
    #define SHADOW_DIST 0.83
#elif SHADOW_QUALITY == 1
    #define SHADOW_DIST 0.81
#else
    #define SHADOW_DIST 0.75
#endif

// Bias e blur são slider livres; a expressão efetiva fica limitada.
#define SHADOW_FIX_FACTOR min(max(float(SHADOW_BIAS), 0.0), 0.5)
#define SHADOW_BLUR_EFF clamp(float(SHADOW_BLUR), 0.0, 8.0)

#if SHADOW_FILTER == 2
    #define SHADOW_SNAP_GRID 16
#else
    #define SHADOW_SNAP_GRID 0
#endif

#if NIGHT_SHADOWS == 0
    #define NIGHT_SHADOW_SOFTEN 0.0
#elif NIGHT_SHADOWS == 1
    #define NIGHT_SHADOW_SOFTEN 0.7
#else
    #define NIGHT_SHADOW_SOFTEN 1.0
#endif

// Iris reversed culling uses this local radius for the unculled voxel area.
const float voxelDistance = 48.0;
const float shadowIntervalSize = 3.0;

const bool shadowtex0Mipmap = false;
const bool shadowtex1Mipmap = false;
const bool shadowColor0Mipmap = false;
const bool shadowColor1Mipmap = false;

// O shadow map DEVE ser limpo a cada frame: texel não coberto pela geometria
// atual fica com depth de frames/câmera anteriores e vira sombra fantasma.
const bool shadowtex0Clear = true;
const bool shadowtex1Clear = true;
const bool shadowcolor0Clear = true;
const bool shadowcolor1Clear = true;

#if !defined NO_SHADOWS || YDREAM_RSM_GI > 0
    const int shadowMapResolution = SHADOW_RESOLUTION;
    // Iris ConstDirective parses shadowDistance as a literal float (not float(N)).
    #if SHADOW_DISTANCE == 48
        const float shadowDistance = 48.0;
    #elif SHADOW_DISTANCE == 64
        const float shadowDistance = 64.0;
    #elif SHADOW_DISTANCE == 80
        const float shadowDistance = 80.0;
    #elif SHADOW_DISTANCE == 96
        const float shadowDistance = 96.0;
    #elif SHADOW_DISTANCE == 128
        const float shadowDistance = 128.0;
    #elif SHADOW_DISTANCE == 160
        const float shadowDistance = 160.0;
    #elif SHADOW_DISTANCE == 192
        const float shadowDistance = 192.0;
    #elif SHADOW_DISTANCE == 256
        const float shadowDistance = 256.0;
    #elif SHADOW_DISTANCE == 384
        const float shadowDistance = 384.0;
    #elif SHADOW_DISTANCE == 512
        const float shadowDistance = 512.0;
    #else
        const float shadowDistance = 256.0;
    #endif
    #define SHADOW_LIMIT float(SHADOW_DISTANCE)
    const float shadowDistanceRenderMul = -1.0;
    const bool shadowHardwareFiltering = true;
    const bool shadowtex1Nearest = false;
#else
    #define SHADOW_DIST 0.0
    #define SHADOW_RES 0
    #define SHADOW_LIMIT 60.0
    const int shadowMapResolution = 100;
    const float shadowDistance = 60.0;
#endif

// Distant Horizons LOD terrain. These options only affect the LOD chunks.
#define DH_TERRAIN_NORMALS 1 // [0 1]
#define DH_COLOR_MATCH 1 // [0 1]
#define DH_COLOR_DESATURATE 0.30 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8]
#define DH_COLOR_BRIGHTNESS 1.00 // [0.60 0.70 0.75 0.80 0.85 0.90 0.95 1.00 1.05 1.10]

// ============================================================================
// SUN OCCLUSION — Sun and moon as absolute light sources.
// When the sun (or moon) is blocked by terrain or Distant Horizons LOD, the
// terrain behind it loses its direct sunlight. Four source/target combinations
// can be enabled independently.
// ============================================================================

// Terrain sun occlusion is now handled by the real shadow map (DH_SHADOWS=1 +
// dhShadow). Keep this disabled so the unused colortex5 pass is compiled out.
#define SUN_OCCLUSION 0                                // [0 1]
#define SUN_OCCLUSION_LOD_BLOCKS_VANILLA 1             // [0 1]
#define SUN_OCCLUSION_VANILLA_BLOCKS_VANILLA 1         // [0 1]
#define SUN_OCCLUSION_LOD_BLOCKS_LOD 1                 // [0 1]
#define SUN_OCCLUSION_VANILLA_BLOCKS_LOD 1             // [0 1]

#define SUN_OCCLUSION_STEPS 24                         // [12 16 20 24 32 48]
#define SUN_OCCLUSION_REACH 320                        // [80 120 160 200 260 320 420 520]
#define SUN_OCCLUSION_SOFTNESS 1.0                     // [0.5 0.75 1.0 1.25 1.5 2.0]
#define SUN_OCCLUSION_BIAS 0.15                        // [0.05 0.10 0.15 0.20 0.30]
#define SUN_OCCLUSION_ANGULAR_GATE 0.1                 // [0.0 0.1 0.2 0.35 0.5]
#define SUN_OCCLUSION_FADE_START 0.75                  // [0.5 0.65 0.75 0.85 0.95]
#define SUN_OCCLUSION_FADE_END 0.95                    // [0.85 0.90 0.95 0.98 1.0]

#if SUN_OCCLUSION == 1 && !defined THE_END && !defined NETHER && !defined UNKNOWN_DIM
    #define SUN_OCCLUSION_ACTIVE
#endif

#define WATER_ABSORPTION 0.10 // [0.02 0.04 0.06 0.08 0.10 0.12 0.14 0.16 0.18 0.20 0.22 0.24 0.26 0.28 0.30 0.32 0.34 0.36 0.38 0.40 0.42 0.44 0.46 0.48 0.50 0.52 0.54 0.56 0.58 0.60 0.62 0.64 0.66 0.68 0.70 0.72 0.74 0.76 0.78 0.80]
#define WATER_TEXTURE 0 // [0 1]
#define AVOID_DARK_LEVEL 0.030 // [0.000 0.005 0.010 0.015 0.020 0.025 0.030 0.035 0.040 0.042 0.045 0.050 0.055 0.060]
#define NIGHT_BRIGHT 0.68 // [0.05 0.10 0.15 0.20 0.25 0.30 0.35 0.40 0.45 0.50 0.55 0.60 0.65 0.68 0.70 0.75 0.80 0.85 0.90]
#define BLACK_ENTITY_FIX 0 // [0 1]
#define ENCHANT_GLINT_COLOR_MODE 3 // [0 1 2 3]
#define ENCHANT_GLINT_STRENGTH 0.7 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define ENCHANT_GLINT_SPEED 1.0 // [0.25 0.5 0.75 1.0 1.5 2.0 3.0]
#define CUSTOM_DIMENSION_STARS 1 // [0 1]
#define END_HORIZON_GLOW 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define END_VERTICAL_HEAT 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define END_COLD_Y 32.0 // [0.0 16.0 32.0 48.0 64.0]
#define END_HOT_Y 192.0 // [96.0 128.0 160.0 192.0 224.0 256.0]

// Mood do End: 0 = Veu de Ciano (identidade padrao), 1 = Expansao Violeta,
// 2 = Horizonte de Cinzas. O mood troca paleta, luz e atmosfera sem novos passes.
#define END_MOOD 0 // [0 1 2]
#define END_MOOD_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0]
#define END_SKY_PALETTE 0 // [0 1 2]
#define END_SKY_DEPTH 1.0 // [0.5 0.75 1.0 1.25 1.5]

// Ceu profundo: nebulosas distantes e campo de estrelas proprio do End.
#define END_NEBULA 1 // [0 1]
#define END_NEBULA_STRENGTH 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]
#define END_STARS 1 // [0 1]
#define END_STAR_DENSITY 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]
#define END_STAR_BRIGHTNESS 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]
#define END_STAR_TWINKLE 1 // [0 1]

// E1/E6: mare de eter e horizonte abissal.
#define END_MIST_DENSITY 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]
#define END_MIST_HEIGHT 160.0 // [96.0 128.0 160.0 192.0 224.0 256.0]
#define END_ABYSS_START 0.0 // [-32.0 -16.0 0.0 16.0 32.0]
#define END_ABYSS_DEPTH 64.0 // [32.0 48.0 64.0 96.0 128.0]

// E7/E8: materiais e portais do End.
#define END_MATERIAL_SHEEN 1 // [0 1]
#define END_PORTAL_BLOOM 1 // [0 1]
#define END_PORTAL_BLOOM_STRENGTH 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5 2.0]

// E9: dominio da ilha central.
#define END_DOMAIN 1 // [0 1]
#define END_DOMAIN_STRENGTH 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]
#define END_DOMAIN_RADIUS 256.0 // [128.0 192.0 256.0 320.0 384.0]

// E3 Veus magneticos, E4 Fendas e E5 Poeira de Memoria.
#define END_AURORA 1 // [0 1]
#define END_AURORA_INTENSITY 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5 2.0]
#define END_AURORA_SPEED 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5 2.0]
#define END_AURORA_RAYS 1 // [0 1]
#define END_RIFTS 0 // [0 1]
#define END_RIFT_DENSITY 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define END_RIFT_BRIGHTNESS 0.6 // [0.0 0.25 0.4 0.6 0.8 1.0]
#define END_RIFT_PULSE 1 // [0 1]
#define END_STAR_SILT 0 // [0 1]
#define END_STAR_SILT_DENSITY 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5 2.0]

// E10 Eco: pulso lento de final image, opcional e desligado por padrao.
#define END_ECHO 0 // [0 1]
#define END_ECHO_STRENGTH 0.35 // [0.0 0.15 0.25 0.35 0.5 0.75]

// Céu base: 0 = Véu de Ciano (padrão), 1 = Abismo Violeta, 2 = Cinza e Brasa.
#if END_SKY_PALETTE == 1
    #define END_BASE_SKY_ZENITH vec3(0.018, 0.010, 0.050)
    #define END_BASE_SKY_MID vec3(0.052, 0.026, 0.110)
    #define END_BASE_SKY_HORIZON vec3(0.210, 0.090, 0.285)
    #define END_BASE_SKY_GLOW vec3(0.84, 0.32, 0.72)
    #define END_BASE_SKY_VOID vec3(0.004, 0.002, 0.010)
#elif END_SKY_PALETTE == 2
    #define END_BASE_SKY_ZENITH vec3(0.030, 0.032, 0.044)
    #define END_BASE_SKY_MID vec3(0.068, 0.062, 0.074)
    #define END_BASE_SKY_HORIZON vec3(0.245, 0.145, 0.090)
    #define END_BASE_SKY_GLOW vec3(0.92, 0.46, 0.18)
    #define END_BASE_SKY_VOID vec3(0.004, 0.004, 0.006)
#else
    #define END_BASE_SKY_ZENITH vec3(0.010, 0.014, 0.040)
    #define END_BASE_SKY_MID vec3(0.024, 0.046, 0.105)
    #define END_BASE_SKY_HORIZON vec3(0.095, 0.165, 0.265)
    #define END_BASE_SKY_GLOW vec3(0.30, 0.68, 0.84)
    #define END_BASE_SKY_VOID vec3(0.003, 0.005, 0.012)
#endif

// Bases do mood 0 (Véu de Ciano). Tudo que o mood troca tem base explícita
// para o mix por END_MOOD_STRENGTH nunca depender de autodefinição.
#define END_BASE_NEBULA_LOW vec3(0.055, 0.190, 0.310)
#define END_BASE_NEBULA_MID vec3(0.155, 0.245, 0.520)
#define END_BASE_NEBULA_HIGH vec3(0.500, 0.285, 0.640)
#define END_BASE_VEIL_LOW vec3(0.16, 0.58, 0.72)
#define END_BASE_VEIL_HIGH vec3(0.42, 0.28, 0.80)
#define END_BASE_RIFT_COLOR vec3(0.48, 0.88, 1.00)
#define END_BASE_MIST_HIGH_TINT vec3(0.78, 0.88, 1.06)
#define END_BASE_MIST_MULT 0.95
#define END_BASE_ABYSS_MULT 1.00
#define END_BASE_VEIL_STRENGTH 0.85
#define END_BASE_RIFT_STRENGTH 0.75
#define END_BASE_SILT_STRENGTH 0.45
#define END_BASE_LIGHT_TINT vec3(1.0)

#if END_MOOD == 1
    // Expansão Violeta: ametista profunda, magenta distante e acentos ciano.
    #define END_MOOD_SKY_ZENITH vec3(0.016, 0.008, 0.048)
    #define END_MOOD_SKY_MID vec3(0.045, 0.020, 0.095)
    #define END_MOOD_SKY_HORIZON vec3(0.205, 0.082, 0.270)
    #define END_MOOD_SKY_GLOW vec3(0.82, 0.30, 0.68)
    #define END_MOOD_SKY_VOID vec3(0.004, 0.002, 0.010)
    #define END_MOOD_NEBULA_LOW vec3(0.160, 0.070, 0.320)
    #define END_MOOD_NEBULA_MID vec3(0.420, 0.150, 0.480)
    #define END_MOOD_NEBULA_HIGH vec3(0.800, 0.340, 0.620)
    #define END_MOOD_VEIL_LOW vec3(0.26, 0.24, 0.82)
    #define END_MOOD_VEIL_HIGH vec3(0.82, 0.36, 0.80)
    #define END_MOOD_RIFT_COLOR vec3(0.90, 0.52, 1.00)
    #define END_MOOD_MIST_HIGH_TINT vec3(0.96, 0.86, 1.10)
    #define END_MOOD_MIST_MULT 1.05
    #define END_MOOD_ABYSS_MULT 0.95
    #define END_MOOD_VEIL_STRENGTH 1.05
    #define END_MOOD_RIFT_STRENGTH 0.85
    #define END_MOOD_SILT_STRENGTH 0.45
    #define END_MOOD_LIGHT_TINT vec3(1.04, 0.92, 1.08)
#elif END_MOOD == 2
    // Horizonte de Cinzas: ardósia fria com um resto de âmbar antigo.
    #define END_MOOD_SKY_ZENITH vec3(0.030, 0.032, 0.044)
    #define END_MOOD_SKY_MID vec3(0.066, 0.060, 0.072)
    #define END_MOOD_SKY_HORIZON vec3(0.240, 0.140, 0.088)
    #define END_MOOD_SKY_GLOW vec3(0.90, 0.45, 0.18)
    #define END_MOOD_SKY_VOID vec3(0.004, 0.004, 0.006)
    #define END_MOOD_NEBULA_LOW vec3(0.100, 0.070, 0.090)
    #define END_MOOD_NEBULA_MID vec3(0.240, 0.130, 0.150)
    #define END_MOOD_NEBULA_HIGH vec3(0.580, 0.270, 0.160)
    #define END_MOOD_VEIL_LOW vec3(0.36, 0.28, 0.38)
    #define END_MOOD_VEIL_HIGH vec3(0.80, 0.46, 0.28)
    #define END_MOOD_RIFT_COLOR vec3(1.00, 0.60, 0.30)
    #define END_MOOD_MIST_HIGH_TINT vec3(1.08, 0.93, 0.82)
    #define END_MOOD_MIST_MULT 1.10
    #define END_MOOD_ABYSS_MULT 1.05
    #define END_MOOD_VEIL_STRENGTH 0.65
    #define END_MOOD_RIFT_STRENGTH 0.55
    #define END_MOOD_SILT_STRENGTH 0.70
    #define END_MOOD_LIGHT_TINT vec3(1.10, 0.94, 0.80)
#else
    // Véu de Ciano: índigo quase preto, azul profundo e correntes ciano/violeta.
    #define END_MOOD_SKY_ZENITH END_BASE_SKY_ZENITH
    #define END_MOOD_SKY_MID END_BASE_SKY_MID
    #define END_MOOD_SKY_HORIZON END_BASE_SKY_HORIZON
    #define END_MOOD_SKY_GLOW END_BASE_SKY_GLOW
    #define END_MOOD_SKY_VOID END_BASE_SKY_VOID
    #define END_MOOD_NEBULA_LOW END_BASE_NEBULA_LOW
    #define END_MOOD_NEBULA_MID END_BASE_NEBULA_MID
    #define END_MOOD_NEBULA_HIGH END_BASE_NEBULA_HIGH
    #define END_MOOD_VEIL_LOW END_BASE_VEIL_LOW
    #define END_MOOD_VEIL_HIGH END_BASE_VEIL_HIGH
    #define END_MOOD_RIFT_COLOR END_BASE_RIFT_COLOR
    #define END_MOOD_MIST_HIGH_TINT END_BASE_MIST_HIGH_TINT
    #define END_MOOD_MIST_MULT END_BASE_MIST_MULT
    #define END_MOOD_ABYSS_MULT END_BASE_ABYSS_MULT
    #define END_MOOD_VEIL_STRENGTH END_BASE_VEIL_STRENGTH
    #define END_MOOD_RIFT_STRENGTH END_BASE_RIFT_STRENGTH
    #define END_MOOD_SILT_STRENGTH END_BASE_SILT_STRENGTH
    #define END_MOOD_LIGHT_TINT END_BASE_LIGHT_TINT
#endif

#define END_SKY_ZENITH mix(END_BASE_SKY_ZENITH, END_MOOD_SKY_ZENITH, END_MOOD_STRENGTH)
#define END_SKY_MID mix(END_BASE_SKY_MID, END_MOOD_SKY_MID, END_MOOD_STRENGTH)
#define END_SKY_HORIZON mix(END_BASE_SKY_HORIZON, END_MOOD_SKY_HORIZON, END_MOOD_STRENGTH)
#define END_SKY_GLOW mix(END_BASE_SKY_GLOW, END_MOOD_SKY_GLOW, END_MOOD_STRENGTH)
#define END_SKY_VOID mix(END_BASE_SKY_VOID, END_MOOD_SKY_VOID, END_MOOD_STRENGTH)
#define END_LIGHT_TINT mix(vec3(1.0), END_MOOD_LIGHT_TINT, END_MOOD_STRENGTH)
#define END_MIST_HIGH_TINT mix(END_BASE_MIST_HIGH_TINT, END_MOOD_MIST_HIGH_TINT, END_MOOD_STRENGTH)
#define END_NEBULA_LOW mix(END_BASE_NEBULA_LOW, END_MOOD_NEBULA_LOW, END_MOOD_STRENGTH)
#define END_NEBULA_MID mix(END_BASE_NEBULA_MID, END_MOOD_NEBULA_MID, END_MOOD_STRENGTH)
#define END_NEBULA_HIGH mix(END_BASE_NEBULA_HIGH, END_MOOD_NEBULA_HIGH, END_MOOD_STRENGTH)
#define END_VEIL_LOW mix(END_BASE_VEIL_LOW, END_MOOD_VEIL_LOW, END_MOOD_STRENGTH)
#define END_VEIL_HIGH mix(END_BASE_VEIL_HIGH, END_MOOD_VEIL_HIGH, END_MOOD_STRENGTH)
#define END_RIFT_COLOR mix(END_BASE_RIFT_COLOR, END_MOOD_RIFT_COLOR, END_MOOD_STRENGTH)
#define END_VEIL_STRENGTH mix(END_BASE_VEIL_STRENGTH, END_MOOD_VEIL_STRENGTH, END_MOOD_STRENGTH)
#define END_RIFT_STRENGTH mix(END_BASE_RIFT_STRENGTH, END_MOOD_RIFT_STRENGTH, END_MOOD_STRENGTH)
#define END_SILT_STRENGTH mix(END_BASE_SILT_STRENGTH, END_MOOD_SILT_STRENGTH, END_MOOD_STRENGTH)
#define END_SCENE_LIGHT 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
// Luz própria do End: fria, azulada e mais contida que o sol do Overworld.
// Direção fixa no zênite; não é um astro desenhado no céu, só a direção da luz.
#define END_LIGHT_DIR vec3(0.0, 1.0, 0.0)
#define END_LIGHT_COLOR vec3(0.100, 0.130, 0.180)
// 0 = paleta do mood atual; 1-4 = sobrescrita explicita do usuario.
#define NETHER_EMBER_COLOR_MODE 0 // [0 1 2 3 4]
#define NETHER_HAZE_GLOW 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define NETHER_STAR_BRIGHTNESS 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define NORTHSTAR_ATMOSPHERE
#define NORTHSTAR_STAR_BRIGHTNESS 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define NORTHSTAR_SUNS 1 // [0 1]
#define NORTHSTAR_SUN_BRIGHTNESS 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define NORTHSTAR_MOON_CLOUDS 0 // [0 1]
#define NORTHSTAR_MARS_CLOUDS 1 // [0 1]
#define NORTHSTAR_MERCURY_CLOUDS 0 // [0 1]
#define NORTHSTAR_VENUS_CLOUDS 0 // [0 1]
#define NORTHSTAR_ORBIT_CLOUDS 0 // [0 1]
#define NORTHSTAR_MOON_SUN_SIZE 0.0047 // [0.002 0.003 0.0047 0.006 0.008]
#define NORTHSTAR_MARS_SUN_SIZE 0.0032 // [0.0015 0.002 0.0032 0.0045 0.006]
#define NORTHSTAR_MERCURY_SUN_SIZE 1.16 // [0.25 0.50 0.75 1.0 1.16 1.25]
#define NORTHSTAR_VENUS_SUN_SIZE 0.0064 // [0.003 0.005 0.0064 0.0081 0.010 0.015]
#ifndef NORTHSTAR_ORBIT_RADIUS
    #define NORTHSTAR_ORBIT_RADIUS 1.0
#endif
#define NORTHSTAR_ORBIT_PLANET_BRIGHTNESS 1.0 // [0.5 0.75 1.0 1.25 1.5]
// Sun size per orbit: 1.0 is the true apparent size of the Sun from that orbit.
#define NORTHSTAR_SUN_SCALE_EARTH 1.0 // [0.5 0.75 1.0 1.5 2.0 3.0 4.0 6.0]
#define NORTHSTAR_SUN_SCALE_MARS 1.0 // [0.5 0.75 1.0 1.5 2.0 3.0 4.0 6.0]
#define NORTHSTAR_SUN_SCALE_MERCURY 0.75 // [0.5 0.75 1.0 1.5 2.0 3.0 4.0 6.0]
#define NORTHSTAR_SUN_SCALE_VENUS 1.0 // [0.5 0.75 1.0 1.5 2.0 3.0 4.0 6.0]
// Light strength on orbits and on the Mercury surface.
#define NORTHSTAR_LIGHT_STRENGTH 1.0 // [0.25 0.5 1.0 1.5 2.0 3.0]
#if defined NORTHSTAR_ORBIT_MERCURY
    #define NORTHSTAR_ORBIT_SUN_SCALE_USED NORTHSTAR_SUN_SCALE_MERCURY
#elif defined NORTHSTAR_ORBIT_VENUS
    #define NORTHSTAR_ORBIT_SUN_SCALE_USED NORTHSTAR_SUN_SCALE_VENUS
#elif defined NORTHSTAR_ORBIT_MARS
    #define NORTHSTAR_ORBIT_SUN_SCALE_USED NORTHSTAR_SUN_SCALE_MARS
#else
    #define NORTHSTAR_ORBIT_SUN_SCALE_USED NORTHSTAR_SUN_SCALE_EARTH
#endif
// Irradiance relative to Earth, 1 / r^2. Mercury's surface and its orbit use the same value.
// Solar flux at each planet, NASA Planetary Fact Sheet (W/m^2). Earth = 1367.6.
#if defined NORTHSTAR_ORBIT_MERCURY
    #define NORTHSTAR_ORBIT_FLUX 9126.6
#elif defined NORTHSTAR_ORBIT_VENUS
    #define NORTHSTAR_ORBIT_FLUX 2613.9
#elif defined NORTHSTAR_ORBIT_MARS
    #define NORTHSTAR_ORBIT_FLUX 589.2
#else
    #define NORTHSTAR_ORBIT_FLUX 1367.6
#endif
#define NORTHSTAR_ORBIT_IRRADIANCE (NORTHSTAR_ORBIT_FLUX / 1367.6)
#define NORTHSTAR_MERCURY_IRRADIANCE (9126.6 / 1367.6)
// Exposure curve for real irradiance: 1.0 is linear (physical, blows out at Mercury), lower compresses bright orbits.
#define NORTHSTAR_IRRADIANCE_CURVE 0.5 // [0.35 0.5 0.75 1.0]
#define NORTHSTAR_ORBIT_IRR_VIEW (pow(NORTHSTAR_ORBIT_IRRADIANCE, NORTHSTAR_IRRADIANCE_CURVE))
#define NORTHSTAR_MERCURY_IRR_VIEW (pow(NORTHSTAR_MERCURY_IRRADIANCE, NORTHSTAR_IRRADIANCE_CURVE))
// Upper limit for planet and sun textures in orbit, relative to Earth-level brightness.
#define NORTHSTAR_ORBIT_MAX_BRIGHTNESS 1.0 // [0.75 1.0 1.25 1.5]
#define NORTHSTAR_MOON_ZENITH_R 0.004 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MOON_ZENITH_G 0.006 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MOON_ZENITH_B 0.012 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MOON_HORIZON_R 0.015 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MOON_HORIZON_G 0.018 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MOON_HORIZON_B 0.025 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MOON_HAZE 0.0 // [0.0 0.05 0.1 0.2 0.4 0.6 0.8 1.0]
#define NORTHSTAR_MOON_SUN_LIGHT 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define NORTHSTAR_MOON_AMBIENT 0.10 // [0.0 0.05 0.10 0.15 0.20 0.30]
#define NORTHSTAR_MARS_ZENITH_R 0.40 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MARS_ZENITH_G 0.27 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MARS_ZENITH_B 0.17 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MARS_HORIZON_R 0.60 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MARS_HORIZON_G 0.40 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MARS_HORIZON_B 0.20 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MARS_HAZE 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5]
#define NORTHSTAR_MARS_CLOUD_DENSITY 0.10 // [0.05 0.10 0.15 0.20 0.30 0.50]
#define NORTHSTAR_MARS_STAR_DUST_FADE 0.45 // [0.0 0.15 0.30 0.45 0.60 0.80]
#define NORTHSTAR_VENUS_OPACITY 1.0 // [0.5 0.75 1.0 1.5 2.0 3.0]
#define NORTHSTAR_VENUS_LIGHT 0.8 // [0.4 0.6 0.8 1.0 1.2]
#define NORTHSTAR_MARS_DUST_TAU 1.0 // [0.2 0.5 1.0 2.0 3.0]
#define NORTHSTAR_MARS_LIGHT 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define NORTHSTAR_MERCURY_ZENITH_R 0.010 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MERCURY_ZENITH_G 0.016 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MERCURY_ZENITH_B 0.034 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MERCURY_HORIZON_R 0.020 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MERCURY_HORIZON_G 0.027 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MERCURY_HORIZON_B 0.040 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_MERCURY_HAZE 0.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5]
#define NORTHSTAR_VENUS_ZENITH_R 0.46 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_VENUS_ZENITH_G 0.31 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_VENUS_ZENITH_B 0.14 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_VENUS_HORIZON_R 0.78 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_VENUS_HORIZON_G 0.60 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_VENUS_HORIZON_B 0.31 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_VENUS_HAZE 1.25 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5]
#define NORTHSTAR_ORBIT_ZENITH_R 0.002 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_ORBIT_ZENITH_G 0.003 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_ORBIT_ZENITH_B 0.009 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_ORBIT_HORIZON_R 0.006 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_ORBIT_HORIZON_G 0.008 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]
#define NORTHSTAR_ORBIT_HORIZON_B 0.018 // [0.0 0.002 0.003 0.004 0.006 0.008 0.009 0.010 0.012 0.015 0.016 0.018 0.020 0.025 0.027 0.028 0.030 0.034 0.035 0.040 0.045 0.075 0.095 0.10 0.14 0.16 0.17 0.20 0.27 0.31 0.40 0.46 0.60 0.78 0.80 1.0]

#if (defined NORTHSTAR_MOON && NORTHSTAR_MOON_CLOUDS == 0) || (defined NORTHSTAR_MARS && NORTHSTAR_MARS_CLOUDS == 0) || (defined NORTHSTAR_MERCURY && NORTHSTAR_MERCURY_CLOUDS == 0) || (defined NORTHSTAR_VENUS && NORTHSTAR_VENUS_CLOUDS == 0) || (defined NORTHSTAR_ORBIT && NORTHSTAR_ORBIT_CLOUDS == 0)
    #define NORTHSTAR_CLOUDS_OFF
#endif
#define BLOOM
#define BLOOM_INTENSITY 1.0 // [0.4 0.6 0.8 1.0 1.2 1.4 1.6 1.8 2.0]
// Multiplicador extra do bloom à noite: faz chamas/lava/lanternas brilharem
// de verdade depois do pôr do sol (0 = desativa o boost noturno).
#define BLOOM_NIGHT_BOOST 1.5 // [0.0 0.5 1.0 1.5 2.0 2.5]
#define BLOOM_THRESHOLD 0.85 // [0.65 0.70 0.75 0.80 0.85 0.90 0.95]
#define CHROMA_ABER 0 // [0 1]
#define CHROMA_ABER_STRENGTH 0.04 // [0.04 0.05 0.06]
#define UNDERWATER_FOG_DENSITY 5.0 // [2.0 3.0 4.0 5.0 6.0 7.0 8.0 9.0 10.0]
// Escurecimento realista por profundidade: 1.0 e o padrao fisico (a luz morre
// exponencialmente com a distancia abaixo da superficie). Valores maiores
// deixam o fundo mais profundo mais escuro/assustador; 0.0 desliga.
#define UNDERWATER_DARKNESS 1.0 // [0.0 0.5 0.75 1.0 1.5 2.0 3.0]
// A partir desta profundidade (em blocos) a agua comeca a virar abismo:
// o escurecimento extra liga aqui e cresce exponencialmente. Rasa (< valor)
// continua clara tipo litoral; fundo de oceano fica quase preto.
#define UNDERWATER_DEEP_THRESHOLD 8.0 // [4.0 6.0 8.0 10.0 12.0 15.0 20.0]
// Caustics: padrao de luz dançante do sol projetado no leito submerso.
#define WATER_CAUSTICS 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
// "Neve marinha": particulas suspensas a deriva que dao volume a agua.
#define UNDERWATER_SNOW 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0]
// Debug subaquatico (DH na agua): 0=off, 1=verde quando o jogo reporta
// "olhos na agua" (barco/freecam mascaram isso), 2=profundidade vertical,
// 3=distancia da fog (composite), 4=validade do dhDepthTex1, 5=fogAmount,
// 6=fogTexture do DH, 7=DH fogAmount (per-fragment).
#define YDREAM_UW_DEBUG 0 // [0 1 2 3 4 5 6 7 8]
#define AERIAL_PERSPECTIVE 0 // [0 1 2]
#define AERIAL_PERSPECTIVE_STRENGTH 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define WETNESS_EFFECTS 0 // [0 1 2]
#define WETNESS_STRENGTH 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define FOG_ADJUST 2.0 // [10.0 8.0 4.0 2.0 1.0]
// #define DEBUG_MODE
#define BLOCKLIGHT_TEMP 0 // [0 1 2 3 4]
// Intensidade geral da luz de bloco (tochas, lanternas, fogo).
#define BLOCKLIGHT_INTENSITY 1.25 // [0.75 1.0 1.25 1.5 1.75 2.0 2.5]
// Contraste do falloff: 0.0 = decaimento original (uniforme); valores altos
// escurecem o "rabo" da luz sem mudar o pico junto à fonte.
#define BLOCKLIGHT_CONTRAST 0.5 // [0.0 0.25 0.5 0.75 1.0 1.5]
#define EMISSIVE_STRENGTH 2.0 // [0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.25 2.5]
#define EMISSIVE_RICHNESS 0.4 // [0.0 0.2 0.4 0.6 0.8 1.0]
#define EMISSIVE_HOTCORE 1.5 // [0.0 0.5 1.0 1.5 2.0]
#define EMISSIVE_NIGHT_BOOST 1.5 // [0.0 0.5 1.0 1.5 2.0]
#define DYN_HAND_LIGHT
// #define IMAGE_SHARPENING
#define SHARPENING 0.4 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]

#define YDREAM_EXPOSURE 1.0 // [0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6]
#define YDREAM_SUN_INTENSITY 1.0 // [0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4]
#define YDREAM_MOON_INTENSITY 1.0 // [0.5 0.7 0.9 1.0 1.2 1.4 1.6 1.8 2.0]
#define YDREAM_HAZE 1.0 // [0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5]
#define CLOUD_BRIGHTNESS 1.0 // [0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4]
#define CLOUD_DENSITY 1.0 // [0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4]
// MORTO (compatibilidade): a câmera dentro da nuvem usa a densidade real do campo; escondido da UI.
#define CLOUD_INTERIOR_DENSITY 2.0 // [1.0 1.25 1.5 2.0 2.5 3.0 4.0]
#define CLOUD_SHADOW_STRENGTH 1.0 // [0.0 0.2 0.4 0.6 0.8 1.0 1.2 1.4 1.6 1.8 2.0]
// How sparse the cloud field is. Higher values leave larger gaps between the
// clouds, lower values close the sky up.
#define CLOUD_SPARSITY 1.15 // [0.6 0.7 0.8 0.9 1.0 1.15 1.3 1.45 1.6]
// Daily cloud coverage. 1 cycles 10 day/night coverage patterns (CLOUD_DAY1..10)
// and eases between dawn, afternoon, dusk and night; 0 keeps the static threshold.
#define CLOUD_DAILY_VARIATION 1 // [0 1]
// Daily patterns in percent of sky covered (0..100), customisable in the
// Clouds > Daily variations tab. Day N uses the values below when the world day
// reaches N (mod 10).
#define CLOUD_DAY1_DAWN 0 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY1_AFTERNOON 20 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY1_DUSK 40 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY1_NIGHT 10 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY2_DAWN 60 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY2_AFTERNOON 20 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY2_DUSK 0 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY2_NIGHT 5 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY3_DAWN 30 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY3_AFTERNOON 60 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY3_DUSK 25 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY3_NIGHT 0 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY4_DAWN 10 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY4_AFTERNOON 50 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY4_DUSK 80 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY4_NIGHT 30 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY5_DAWN 80 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY5_AFTERNOON 40 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY5_DUSK 15 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY5_NIGHT 45 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY6_DAWN 45 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY6_AFTERNOON 10 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY6_DUSK 65 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY6_NIGHT 20 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY7_DAWN 25 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY7_AFTERNOON 75 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY7_DUSK 35 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY7_NIGHT 10 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY8_DAWN 90 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY8_AFTERNOON 55 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY8_DUSK 20 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY8_NIGHT 5 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY9_DAWN 15 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY9_AFTERNOON 35 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY9_DUSK 60 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY9_NIGHT 70 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY10_DAWN 50 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY10_AFTERNOON 90 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY10_DUSK 70 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]
#define CLOUD_DAY10_NIGHT 40 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100]

// Size of the cloud shapes. Values above 1 give smaller, more broken clouds,
// values below 1 give larger, calmer banks.
#define CLOUD_PATTERN_SCALE 1.0 // [0.5 0.65 0.8 1.0 1.2 1.5 2.0]
// Weight of the fine detail layer that breaks up the repeating cloud pattern.
#define CLOUD_DETAIL_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define FOLIAGE_SATURATION 1.0 // [0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4]
#define FOLIAGE_BRIGHTNESS 1.0 // [0.7 0.8 0.9 1.0 1.1 1.2 1.3]
// 1 = folhas e grama usam o mesmo caminho de luz do terreno (mesma sombra,
// mesma forca do sol e mesma luz ambiente). 0 = caminho antigo da folhagem,
// que clareia a sombra e aumenta a luz do sol nas plantas.
#define FOLIAGE_MATCH_LIGHT 1 // [0 1]
// Brilho extra do sol somado a folhagem iluminada. E multiplicado pela sombra
// real, entao some na sombra como o resto do terreno. 0 desliga o brilho.
#define FOLIAGE_SUN_BOOST 0.18 // [0.0 0.05 0.1 0.14 0.18 0.25 0.35 0.5]
#define YDREAM_CONTRAST 1.0 // [0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2]
#define YDREAM_SATURATION 1.05 // [0.6 0.7 0.8 0.9 1.0 1.05 1.1 1.2 1.3 1.4]
#define VIGNETTE_STRENGTH 0.28 // [0.1 0.15 0.2 0.25 0.28 0.3 0.35 0.4 0.45 0.5 0.55 0.6]
#define RAIN_ATMOSPHERE_STRENGTH 1.0 // [0.5 0.7 0.85 1.0 1.15 1.3 1.5]
#define RAIN_OPACITY 1.0 // [0.4 0.6 0.8 1.0 1.2 1.4]
// Densidade extra das nuvens durante a chuva. 1.0 mantém o visual sem reforço.
#define RAIN_CLOUD_DENSITY 6.0 // [1.0 2.0 3.0 4.0 6.0 8.0 10.0]

#define AA_MODE 2 // [0 1 2 3 4 5]
#define ATAA_QUALITY 1 // [0 1 2]
// TAA debug view, drawn on screen so the stage that fails can be seen.
// 0 = off, 1 = history valid (green) / invalid (red), 2 = history age,
// 3 = motion size, 4 = left half raw frame, right half after TAA.
#define YDREAM_TAA_DEBUG 0 // [0 1 2 3 4]
// Escondido da interface: nao funcionava. Paletas mantidas para o update 0.7.
#define COLOR_SCHEME 0

#if COLOR_SCHEME == 1
    #define GLINT_SCHEME_LOW vec3(1.0, 0.72, 0.22)
    #define GLINT_SCHEME_HIGH vec3(1.0, 0.28, 0.42)
#elif COLOR_SCHEME == 2
    #define GLINT_SCHEME_LOW vec3(0.30, 0.95, 1.0)
    #define GLINT_SCHEME_HIGH vec3(0.50, 0.62, 1.0)
#elif COLOR_SCHEME == 3
    #define GLINT_SCHEME_LOW vec3(1.0, 0.20, 0.85)
    #define GLINT_SCHEME_HIGH vec3(0.25, 0.60, 1.0)
#elif COLOR_SCHEME == 4
    #define GLINT_SCHEME_LOW vec3(1.0, 0.38, 0.12)
    #define GLINT_SCHEME_HIGH vec3(0.80, 0.10, 0.38)
#elif COLOR_SCHEME == 5
    #define GLINT_SCHEME_LOW vec3(0.55, 1.0, 0.85)
    #define GLINT_SCHEME_HIGH vec3(0.85, 0.62, 1.0)
#elif COLOR_SCHEME == 6
    #define GLINT_SCHEME_LOW vec3(0.20, 1.0, 0.80)
    #define GLINT_SCHEME_HIGH vec3(0.30, 0.55, 1.0)
#elif COLOR_SCHEME == 7
    #define GLINT_SCHEME_LOW vec3(0.65, 0.45, 1.0)
    #define GLINT_SCHEME_HIGH vec3(1.0, 0.35, 0.80)
#elif COLOR_SCHEME == 8
    #define GLINT_SCHEME_LOW vec3(0.40, 1.0, 0.55)
    #define GLINT_SCHEME_HIGH vec3(0.25, 0.75, 0.85)
#elif COLOR_SCHEME == 9
    #define GLINT_SCHEME_LOW vec3(1.0, 0.82, 0.30)
    #define GLINT_SCHEME_HIGH vec3(0.95, 0.35, 0.35)
#elif COLOR_SCHEME == 10
    #define GLINT_SCHEME_LOW vec3(0.30, 0.70, 1.0)
    #define GLINT_SCHEME_HIGH vec3(0.55, 0.45, 1.0)
#else
    #define GLINT_SCHEME_LOW vec3(0.12, 1.0, 0.50)
    #define GLINT_SCHEME_HIGH vec3(0.58, 0.28, 1.0)
#endif
#define AURORA_COVERAGE 1 // [0 1 2]
#define AURORA_BIOME 0 // [0 1]
#define FOG_SUN_SCATTER 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define BLOOM_DAY_SUPPRESSION 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5 2.0]
#define RAINBOW 0 // [0 1]
#define METEOR_SHOWER 0 // [0 1]
#define PIXELATION 0 // [0 2 3 4 6 8]
#define STAR_DENSITY 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define NIGHT_SKY_DARKNESS 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define NIGHT_AIRGLOW 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define AURORA_PALETTE 0 // [0 1 2 3 4 5 6 7 8 9]
#define NIGHT_LOOK 1 // [0 1 2]
#define AURORA_LIGHT 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define AURORA_SPEED 1.0 // [0.25 0.5 0.75 1.0 1.5 2.0 3.0]
#define AURORA_RAYS 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]
#define AURORA_THICKNESS 1.0 // [0.5 0.75 1.0 1.5 2.0 3.0]
#define AURORA_HEIGHT_OFFSET 0.0 // [-0.08 -0.04 0.0 0.05 0.10 0.15 0.20]
#define AURORA_PATCHINESS 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define AURORA_SHIMMER 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define AURORA_DIRECTION 0 // [0 1 2 3 4 5 6 7]
#define AURORA_GRADIENT 1.0 // [0.5 0.75 1.0 1.5 2.0]
#define AURORA_CUSTOM_LOW_R 0.12 // [0.0 0.1 0.12 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define AURORA_CUSTOM_LOW_G 1.0 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define AURORA_CUSTOM_LOW_B 0.5 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define AURORA_CUSTOM_HIGH_R 0.6 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define AURORA_CUSTOM_HIGH_G 0.3 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define AURORA_CUSTOM_HIGH_B 1.0 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define LENS_FLARE 0 // [0 1 2]
#define LENS_FLARE_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define ATMOSPHERE_LAYER 1 // [0 1]
#define ATMOSPHERE_START 400 // [200 300 400 500 600]
#define ATMOSPHERE_END 1200 // [800 900 1000 1100 1200]
#define ATMOSPHERE_DENSITY 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define SPACE_STARS 1.0 // [0.0 0.5 1.0 1.5 2.0]
// #define COLORED_GODRAYS
#define PBR_MODE 0 // [0 1 2]
#define INT_PBR_BUMP 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define INT_PBR_SHINE 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define PBR_NORMAL_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5]
#define PBR_SPECULAR_STRENGTH 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define PBR_EMISSION_STRENGTH 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define POM_MODE 0 // [0 1]
#define POM_DEPTH 0.045 // [0.015 0.025 0.035 0.045 0.06 0.08 0.10]
#define POM_QUALITY 1 // [0 1 2]

#if POM_QUALITY == 0
    #define POM_STEPS 12
#elif POM_QUALITY == 2
    #define POM_STEPS 32
#else
    #define POM_STEPS 20
#endif


#define LIGHT_SUNSET_COLOR_R 1 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define LIGHT_SUNSET_COLOR_G 0.59 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define LIGHT_SUNSET_COLOR_B 0.35 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define LIGHT_DAY_COLOR_R 0.90 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define LIGHT_DAY_COLOR_G 0.84 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define LIGHT_DAY_COLOR_B 0.79 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define LIGHT_NIGHT_COLOR_R 0.05 // [0.0 0.001 0.002 0.003 0.004 0.005 0.006 0.007 0.008 0.009 0.01 0.011 0.012 0.013 0.014 0.015 0.016 0.017 0.018 0.019 0.02 0.021 0.022 0.023 0.024 0.025 0.026 0.027 0.028 0.029 0.03 0.031 0.032 0.033 0.034 0.035 0.036 0.037 0.038 0.039 0.04 0.041 0.042 0.043 0.044 0.045 0.046 0.047 0.048 0.049 0.05 0.051 0.052 0.053 0.054 0.055 0.056 0.057 0.058 0.059 0.06 0.061 0.062 0.063 0.064 0.065 0.066 0.067 0.068 0.069 0.07 0.071 0.072 0.073 0.074 0.075 0.076 0.077 0.078 0.079 0.08 0.081 0.082 0.083 0.084 0.085 0.086 0.087 0.088 0.089 0.09 0.091 0.092 0.093 0.094 0.095 0.096 0.097 0.098 0.099 0.1 0.101 0.102 0.103 0.104 0.105 0.106 0.107 0.108 0.109 0.11 0.111 0.112 0.113 0.114 0.115 0.116 0.117 0.118 0.119 0.12 0.121 0.122 0.123 0.124 0.125 0.126 0.127 0.128 0.129 0.13 0.131 0.132 0.133 0.134 0.135 0.136 0.137 0.138 0.139 0.14 0.141 0.142 0.143 0.144 0.145 0.146 0.147 0.148 0.149 0.15]
#define LIGHT_NIGHT_COLOR_G 0.05 // [0.0 0.001 0.002 0.003 0.004 0.005 0.006 0.007 0.008 0.009 0.01 0.011 0.012 0.013 0.014 0.015 0.016 0.017 0.018 0.019 0.02 0.021 0.022 0.023 0.024 0.025 0.026 0.027 0.028 0.029 0.03 0.031 0.032 0.033 0.034 0.035 0.036 0.037 0.038 0.039 0.04 0.041 0.042 0.043 0.044 0.045 0.046 0.047 0.048 0.049 0.05 0.051 0.052 0.053 0.054 0.055 0.056 0.057 0.058 0.059 0.06 0.061 0.062 0.063 0.064 0.065 0.066 0.067 0.068 0.069 0.07 0.071 0.072 0.073 0.074 0.075 0.076 0.077 0.078 0.079 0.08 0.081 0.082 0.083 0.084 0.085 0.086 0.087 0.088 0.089 0.09 0.091 0.092 0.093 0.094 0.095 0.096 0.097 0.098 0.099 0.1 0.101 0.102 0.103 0.104 0.105 0.106 0.107 0.108 0.109 0.11 0.111 0.112 0.113 0.114 0.115 0.116 0.117 0.118 0.119 0.12 0.121 0.122 0.123 0.124 0.125 0.126 0.127 0.128 0.129 0.13 0.131 0.132 0.133 0.134 0.135 0.136 0.137 0.138 0.139 0.14 0.141 0.142 0.143 0.144 0.145 0.146 0.147 0.148 0.149 0.15]
#define LIGHT_NIGHT_COLOR_B 0.06 // [0.0 0.001 0.002 0.003 0.004 0.005 0.006 0.007 0.008 0.009 0.01 0.011 0.012 0.013 0.014 0.015 0.016 0.017 0.018 0.019 0.02 0.021 0.022 0.023 0.024 0.025 0.026 0.027 0.028 0.029 0.03 0.031 0.032 0.033 0.034 0.035 0.036 0.037 0.038 0.039 0.04 0.041 0.042 0.043 0.044 0.045 0.046 0.047 0.048 0.049 0.05 0.051 0.052 0.053 0.054 0.055 0.056 0.057 0.058 0.059 0.06 0.061 0.062 0.063 0.064 0.065 0.066 0.067 0.068 0.069 0.07 0.071 0.072 0.073 0.074 0.075 0.076 0.077 0.078 0.079 0.08 0.081 0.082 0.083 0.084 0.085 0.086 0.087 0.088 0.089 0.09 0.091 0.092 0.093 0.094 0.095 0.096 0.097 0.098 0.099 0.1 0.101 0.102 0.103 0.104 0.105 0.106 0.107 0.108 0.109 0.11 0.111 0.112 0.113 0.114 0.115 0.116 0.117 0.118 0.119 0.12 0.121 0.122 0.123 0.124 0.125 0.126 0.127 0.128 0.129 0.13 0.131 0.132 0.133 0.134 0.135 0.136 0.137 0.138 0.139 0.14 0.141 0.142 0.143 0.144 0.145 0.146 0.147 0.148 0.149 0.15]
#define ZENITH_SUNSET_COLOR_R 0.14 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define ZENITH_SUNSET_COLOR_G 0.24 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define ZENITH_SUNSET_COLOR_B 0.36 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define ZENITH_DAY_COLOR_R 0.14 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define ZENITH_DAY_COLOR_G 0.24 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define ZENITH_DAY_COLOR_B 0.36 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define ZENITH_NIGHT_COLOR_R 0.014 // [0.0 0.001 0.002 0.003 0.004 0.005 0.006 0.007 0.008 0.009 0.01 0.011 0.012 0.013 0.014 0.015 0.016 0.017 0.018 0.019 0.02 0.021 0.022 0.023 0.024 0.025 0.026 0.027 0.028 0.029 0.03 0.031 0.032 0.033 0.034 0.035 0.036 0.037 0.038 0.039 0.04 0.041 0.042 0.043 0.044 0.045 0.046 0.047 0.048 0.049 0.05 0.051 0.052 0.053 0.054 0.055 0.056 0.057 0.058 0.059 0.06 0.061 0.062 0.063 0.064 0.065 0.066 0.067 0.068 0.069 0.07 0.071 0.072 0.073 0.074 0.075 0.076 0.077 0.078 0.079 0.08 0.081 0.082 0.083 0.084 0.085 0.086 0.087 0.088 0.089 0.09 0.091 0.092 0.093 0.094 0.095 0.096 0.097 0.098 0.099 0.1 0.101 0.102 0.103 0.104 0.105 0.106 0.107 0.108 0.109 0.11 0.111 0.112 0.113 0.114 0.115 0.116 0.117 0.118 0.119 0.12 0.121 0.122 0.123 0.124 0.125 0.126 0.127 0.128 0.129 0.13 0.131 0.132 0.133 0.134 0.135 0.136 0.137 0.138 0.139 0.14 0.141 0.142 0.143 0.144 0.145 0.146 0.147 0.148 0.149 0.15]
#define ZENITH_NIGHT_COLOR_G 0.019 // [0.0 0.001 0.002 0.003 0.004 0.005 0.006 0.007 0.008 0.009 0.01 0.011 0.012 0.013 0.014 0.015 0.016 0.017 0.018 0.019 0.02 0.021 0.022 0.023 0.024 0.025 0.026 0.027 0.028 0.029 0.03 0.031 0.032 0.033 0.034 0.035 0.036 0.037 0.038 0.039 0.04 0.041 0.042 0.043 0.044 0.045 0.046 0.047 0.048 0.049 0.05 0.051 0.052 0.053 0.054 0.055 0.056 0.057 0.058 0.059 0.06 0.061 0.062 0.063 0.064 0.065 0.066 0.067 0.068 0.069 0.07 0.071 0.072 0.073 0.074 0.075 0.076 0.077 0.078 0.079 0.08 0.081 0.082 0.083 0.084 0.085 0.086 0.087 0.088 0.089 0.09 0.091 0.092 0.093 0.094 0.095 0.096 0.097 0.098 0.099 0.1 0.101 0.102 0.103 0.104 0.105 0.106 0.107 0.108 0.109 0.11 0.111 0.112 0.113 0.114 0.115 0.116 0.117 0.118 0.119 0.12 0.121 0.122 0.123 0.124 0.125 0.126 0.127 0.128 0.129 0.13 0.131 0.132 0.133 0.134 0.135 0.136 0.137 0.138 0.139 0.14 0.141 0.142 0.143 0.144 0.145 0.146 0.147 0.148 0.149 0.15]
#define ZENITH_NIGHT_COLOR_B 0.025 // [0.0 0.001 0.002 0.003 0.004 0.005 0.006 0.007 0.008 0.009 0.01 0.011 0.012 0.013 0.014 0.015 0.016 0.017 0.018 0.019 0.02 0.021 0.022 0.023 0.024 0.025 0.026 0.027 0.028 0.029 0.03 0.031 0.032 0.033 0.034 0.035 0.036 0.037 0.038 0.039 0.04 0.041 0.042 0.043 0.044 0.045 0.046 0.047 0.048 0.049 0.05 0.051 0.052 0.053 0.054 0.055 0.056 0.057 0.058 0.059 0.06 0.061 0.062 0.063 0.064 0.065 0.066 0.067 0.068 0.069 0.07 0.071 0.072 0.073 0.074 0.075 0.076 0.077 0.078 0.079 0.08 0.081 0.082 0.083 0.084 0.085 0.086 0.087 0.088 0.089 0.09 0.091 0.092 0.093 0.094 0.095 0.096 0.097 0.098 0.099 0.1 0.101 0.102 0.103 0.104 0.105 0.106 0.107 0.108 0.109 0.11 0.111 0.112 0.113 0.114 0.115 0.116 0.117 0.118 0.119 0.12 0.121 0.122 0.123 0.124 0.125 0.126 0.127 0.128 0.129 0.13 0.131 0.132 0.133 0.134 0.135 0.136 0.137 0.138 0.139 0.14 0.141 0.142 0.143 0.144 0.145 0.146 0.147 0.148 0.149 0.15]
#define HORIZON_SUNSET_COLOR_R 1.0 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define HORIZON_SUNSET_COLOR_G 0.65 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define HORIZON_SUNSET_COLOR_B 0.38 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define HORIZON_DAY_COLOR_R 0.65 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define HORIZON_DAY_COLOR_G 0.91 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define HORIZON_DAY_COLOR_B 1.3 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define HORIZON_NIGHT_COLOR_R 0.021 // [0.0 0.001 0.002 0.003 0.004 0.005 0.006 0.007 0.008 0.009 0.01 0.011 0.012 0.013 0.014 0.015 0.016 0.017 0.018 0.019 0.02 0.021 0.022 0.023 0.024 0.025 0.026 0.027 0.028 0.029 0.03 0.031 0.032 0.033 0.034 0.035 0.036 0.037 0.038 0.039 0.04 0.041 0.042 0.043 0.044 0.045 0.046 0.047 0.048 0.049 0.05 0.051 0.052 0.053 0.054 0.055 0.056 0.057 0.058 0.059 0.06 0.061 0.062 0.063 0.064 0.065 0.066 0.067 0.068 0.069 0.07 0.071 0.072 0.073 0.074 0.075 0.076 0.077 0.078 0.079 0.08 0.081 0.082 0.083 0.084 0.085 0.086 0.087 0.088 0.089 0.09 0.091 0.092 0.093 0.094 0.095 0.096 0.097 0.098 0.099 0.1 0.101 0.102 0.103 0.104 0.105 0.106 0.107 0.108 0.109 0.11 0.111 0.112 0.113 0.114 0.115 0.116 0.117 0.118 0.119 0.12 0.121 0.122 0.123 0.124 0.125 0.126 0.127 0.128 0.129 0.13 0.131 0.132 0.133 0.134 0.135 0.136 0.137 0.138 0.139 0.14 0.141 0.142 0.143 0.144 0.145 0.146 0.147 0.148 0.149 0.15]
#define HORIZON_NIGHT_COLOR_G 0.031 // [0.0 0.001 0.002 0.003 0.004 0.005 0.006 0.007 0.008 0.009 0.01 0.011 0.012 0.013 0.014 0.015 0.016 0.017 0.018 0.019 0.02 0.021 0.022 0.023 0.024 0.025 0.026 0.027 0.028 0.029 0.03 0.031 0.032 0.033 0.034 0.035 0.036 0.037 0.038 0.039 0.04 0.041 0.042 0.043 0.044 0.045 0.046 0.047 0.048 0.049 0.05 0.051 0.052 0.053 0.054 0.055 0.056 0.057 0.058 0.059 0.06 0.061 0.062 0.063 0.064 0.065 0.066 0.067 0.068 0.069 0.07 0.071 0.072 0.073 0.074 0.075 0.076 0.077 0.078 0.079 0.08 0.081 0.082 0.083 0.084 0.085 0.086 0.087 0.088 0.089 0.09 0.091 0.092 0.093 0.094 0.095 0.096 0.097 0.098 0.099 0.1 0.101 0.102 0.103 0.104 0.105 0.106 0.107 0.108 0.109 0.11 0.111 0.112 0.113 0.114 0.115 0.116 0.117 0.118 0.119 0.12 0.121 0.122 0.123 0.124 0.125 0.126 0.127 0.128 0.129 0.13 0.131 0.132 0.133 0.134 0.135 0.136 0.137 0.138 0.139 0.14 0.141 0.142 0.143 0.144 0.145 0.146 0.147 0.148 0.149 0.15]
#define HORIZON_NIGHT_COLOR_B 0.039 // [0.0 0.001 0.002 0.003 0.004 0.005 0.006 0.007 0.008 0.009 0.01 0.011 0.012 0.013 0.014 0.015 0.016 0.017 0.018 0.019 0.02 0.021 0.022 0.023 0.024 0.025 0.026 0.027 0.028 0.029 0.03 0.031 0.032 0.033 0.034 0.035 0.036 0.037 0.038 0.039 0.04 0.041 0.042 0.043 0.044 0.045 0.046 0.047 0.048 0.049 0.05 0.051 0.052 0.053 0.054 0.055 0.056 0.057 0.058 0.059 0.06 0.061 0.062 0.063 0.064 0.065 0.066 0.067 0.068 0.069 0.07 0.071 0.072 0.073 0.074 0.075 0.076 0.077 0.078 0.079 0.08 0.081 0.082 0.083 0.084 0.085 0.086 0.087 0.088 0.089 0.09 0.091 0.092 0.093 0.094 0.095 0.096 0.097 0.098 0.099 0.1 0.101 0.102 0.103 0.104 0.105 0.106 0.107 0.108 0.109 0.11 0.111 0.112 0.113 0.114 0.115 0.116 0.117 0.118 0.119 0.12 0.121 0.122 0.123 0.124 0.125 0.126 0.127 0.128 0.129 0.13 0.131 0.132 0.133 0.134 0.135 0.136 0.137 0.138 0.139 0.14 0.141 0.142 0.143 0.144 0.145 0.146 0.147 0.148 0.149 0.15]
#define WATER_COLOR_R 0.05 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define WATER_COLOR_G 0.1 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define WATER_COLOR_B 0.11 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define ENCHANT_GLINT_COLOR_R 0.62 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define ENCHANT_GLINT_COLOR_G 0.28 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define ENCHANT_GLINT_COLOR_B 1.0 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]
#define NV_COLOR_R 0.5 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0]
#define NV_COLOR_G 0.8 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0]
#define NV_COLOR_B 1.0 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0]
#define OMNI_TINT_CUSTOM 0.3 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.2 0.21 0.22 0.23 0.24 0.25 0.26 0.27 0.28 0.29 0.3 0.31 0.32 0.33 0.34 0.35 0.36 0.37 0.38 0.39 0.4 0.41 0.42 0.43 0.44 0.45 0.46 0.47 0.48 0.49 0.5 0.51 0.52 0.53 0.54 0.55 0.56 0.57 0.58 0.59 0.6 0.61 0.62 0.63 0.64 0.65 0.66 0.67 0.68 0.69 0.7 0.71 0.72 0.73 0.74 0.75 0.76 0.77 0.78 0.79 0.8 0.81 0.82 0.83 0.84 0.85 0.86 0.87 0.88 0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.1 1.11 1.12 1.13 1.14 1.15 1.16 1.17 1.18 1.19 1.2 1.21 1.22 1.23 1.24 1.25 1.26 1.27 1.28 1.29 1.3 1.31 1.32 1.33 1.34 1.35 1.36 1.37 1.38 1.39 1.4 1.41 1.42 1.43 1.44 1.45 1.46 1.47 1.48 1.49 1.5]

#if YDREAM_COLOR_STYLE == 0
    #define ZENITH_SKY_RAIN_COLOR vec3(.72, .84, .96)
    #define HORIZON_SKY_RAIN_COLOR vec3(0.38, 0.42, 0.47)
    #define STYLE_CLOUD_TYPE 0
    #define CLOUD_VOL_STYLE 0
    #define VANILLA_WATER
    #define WATER_COLOR_SOURCE 1
    #define YDREAM_WATER_TURBULENCE 2.4
    #define STYLE_REFLECTION 1
    #define STYLE_WATER_FRESNEL 2.0
    #define STYLE_FOAM 0
    #define STYLE_GLITTER 0
    #define STYLE_DEPTH_TINT 0.6
    #define STYLE_WATER_COLOR vec3(0.060, 0.180, 0.140)
    #define STYLE_STARS 2
    #define STYLE_AURORA 0
    #define STYLE_SHOOTING 0
    #define STYLE_SUN_DISK 0
    #define STYLE_SUN_HALO 0
    #define STYLE_HALO_MULT 1.0
    #define STYLE_LENS_FLARE 0
    #define STYLE_LETTERBOX 0
    #define STYLE_OUTLINES 0
    #define STYLE_CEL 0
    #define STYLE_NIGHT_LOOK 1
    #define STYLE_MOON_DISK 0
    #define STYLE_AERIAL 0
    #define STYLE_WETNESS 1
    #define STYLE_SKY_MODEL 0
    #define YDREAM_STYLE_EXPOSURE_MULT 1.0
    #define YDREAM_STYLE_SUN_MULT 1.0
    #define YDREAM_STYLE_MOON_MULT 1.0
    #define YDREAM_STYLE_SATURATION_MULT 1.0
    #define YDREAM_STYLE_CONTRAST_MULT 1.0
    #define YDREAM_STYLE_HAZE_MULT 1.0
    #define YDREAM_STYLE_BLOOM_MULT 0.55
    #define STYLE_CLOUD_GLOW_MULT 1.0
    #define STYLE_CLOUD_CONTRAST 1.0
    #define STYLE_SUN_GLOW 0.40
    #define STYLE_SUN_CORE 1.0
    #define STYLE_MOON_GLOW 0.55
    #define STYLE_TWILIGHT 0.95
    #define STYLE_VIGNETTE 0
    #define STYLE_GRAIN 0
    #define STYLE_VIBRANCE 0.05
    #define STYLE_SUN_RADIUS 3.1
    #define STYLE_MOON_RADIUS 3.3
    #define STYLE_FLARE_STRENGTH 1.0
    #define STYLE_ANAMORPHIC_MULT 0.6
    #define STYLE_BLOOM_TINT vec3(1.0)
    #define STYLE_TONEMAP 1
    #define STYLE_AMBIENT_MULT 1.10
    #define STYLE_GODRAY_MULT 0.65
    #define STYLE_GROUND_FOG 0
    #define STYLE_FOG_MULT 1.0
    #define STYLE_SPLIT_SHADOW vec3(0.0)
    #define STYLE_SPLIT_HIGH vec3(0.0)
    #define STYLE_SPLIT_STRENGTH 0.0
#elif YDREAM_COLOR_STYLE == 2
    #define ZENITH_SKY_RAIN_COLOR vec3(.55, .62, .71)
    #define HORIZON_SKY_RAIN_COLOR vec3(0.34, 0.38, 0.43)
    #define STYLE_CLOUD_TYPE 2
    #define CLOUD_VOL_STYLE 0
    #define WATER_COLOR_SOURCE 0
    #define YDREAM_WATER_TURBULENCE 0.85
    #define STYLE_REFLECTION 2
    #define STYLE_WATER_FRESNEL 5.0
    #define STYLE_FOAM 1
    #define STYLE_GLITTER 1
    #define STYLE_DEPTH_TINT 1.0
    #define STYLE_WATER_COLOR vec3(0.020, 0.125, 0.175)
    #define STYLE_STARS 1
    #define STYLE_AURORA 0
    #define STYLE_SHOOTING 0
    #define STYLE_SUN_DISK 1
    #define STYLE_SUN_HALO 0
    #define STYLE_HALO_MULT 0.85
    #define STYLE_LENS_FLARE 1
    #define STYLE_LETTERBOX 0
    #define STYLE_OUTLINES 0
    #define STYLE_CEL 0
    #define STYLE_NIGHT_LOOK 1
    #define STYLE_MOON_DISK 1
    #define STYLE_AERIAL 1
    #define STYLE_WETNESS 1
    #define STYLE_SKY_MODEL 1
    #define YDREAM_STYLE_EXPOSURE_MULT 1.14
    #define YDREAM_STYLE_SUN_MULT 1.08
    #define YDREAM_STYLE_MOON_MULT 1.35
    #define YDREAM_STYLE_SATURATION_MULT 1.16
    #define YDREAM_STYLE_CONTRAST_MULT 1.05
    #define YDREAM_STYLE_HAZE_MULT 1.0
    #define YDREAM_STYLE_BLOOM_MULT 0.72
    #define STYLE_CLOUD_GLOW_MULT 1.0
    #define STYLE_CLOUD_CONTRAST 1.2
    #define STYLE_SUN_GLOW 0.17
    #define STYLE_SUN_CORE 1.0
    #define STYLE_MOON_GLOW 0.8
    #define STYLE_TWILIGHT 1.0
    #define STYLE_VIGNETTE 0
    #define STYLE_GRAIN 0
    #define STYLE_VIBRANCE 0.20
    #define STYLE_SUN_RADIUS 1.3
    #define STYLE_MOON_RADIUS 1.8
    #define STYLE_FLARE_STRENGTH 0.6
    #define STYLE_ANAMORPHIC_MULT 0.35
    #define STYLE_BLOOM_TINT vec3(1.0, 0.96, 0.90)
    #define STYLE_TONEMAP 2
    #define STYLE_AMBIENT_MULT 1.16
    #define STYLE_GODRAY_MULT 0.9
    #define STYLE_GROUND_FOG 1
    #define STYLE_FOG_MULT 1.0
    #define STYLE_SPLIT_SHADOW vec3(0.06, 0.11, 0.22)
    #define STYLE_SPLIT_HIGH vec3(0.24, 0.16, 0.07)
    #define STYLE_SPLIT_STRENGTH 0.14
    #define STYLE_COOL_GRADE 0.12
#elif YDREAM_COLOR_STYLE == 3
    #define ZENITH_SKY_RAIN_COLOR vec3(.55, .64, .74)
    #define HORIZON_SKY_RAIN_COLOR vec3(0.30, 0.34, 0.39)
    #define STYLE_CLOUD_TYPE 2
    #define CLOUD_VOL_STYLE 0
    #define WATER_COLOR_SOURCE 0
    #define YDREAM_WATER_TURBULENCE 0.85
    #define STYLE_REFLECTION 2
    #define STYLE_WATER_FRESNEL 3.5
    #define STYLE_FOAM 1
    #define STYLE_GLITTER 1
    #define STYLE_DEPTH_TINT 1.0
    #define STYLE_WATER_COLOR vec3(0.018, 0.145, 0.26)
    #define STYLE_STARS 1
    #define STYLE_AURORA 1
    #define STYLE_SHOOTING 1
    #define STYLE_SUN_DISK 1
    #define STYLE_SUN_HALO 0
    #define STYLE_HALO_MULT 0.8
    #define STYLE_LENS_FLARE 1
    #define STYLE_LETTERBOX 1
    #define STYLE_OUTLINES 0
    #define STYLE_CEL 0
    #define STYLE_NIGHT_LOOK 2
    #define STYLE_MOON_DISK 1
    #define STYLE_AERIAL 1
    #define STYLE_WETNESS 1
    #define STYLE_SKY_MODEL 0
    #define YDREAM_STYLE_EXPOSURE_MULT 1.1
    #define YDREAM_STYLE_SUN_MULT 1.1
    #define YDREAM_STYLE_MOON_MULT 1.7
    #define YDREAM_STYLE_SATURATION_MULT 0.94
    #define YDREAM_STYLE_CONTRAST_MULT 1.06
    #define YDREAM_STYLE_HAZE_MULT 0.9
    #define YDREAM_STYLE_BLOOM_MULT 1.1
    #define STYLE_CLOUD_GLOW_MULT 1.1
    #define STYLE_CLOUD_CONTRAST 1.1
    #define STYLE_SUN_GLOW 1.15
    #define STYLE_SUN_CORE 1.1
    #define STYLE_MOON_GLOW 1.0
    #define STYLE_TWILIGHT 1.1
    #define STYLE_VIGNETTE 1
    #define STYLE_GRAIN 1
    #define STYLE_VIBRANCE 0.10
    #define STYLE_SUN_RADIUS 2.2
    #define STYLE_MOON_RADIUS 2.6
    #define STYLE_FLARE_STRENGTH 1.3
    #define STYLE_ANAMORPHIC_MULT 1.4
    #define STYLE_BLOOM_TINT vec3(1.0, 0.82, 0.66)
    #define STYLE_TONEMAP 3
    #define STYLE_AMBIENT_MULT 0.98
    #define STYLE_GODRAY_MULT 1.45
    #define STYLE_GROUND_FOG 1
    #define STYLE_FOG_MULT 1.0
    // O split-tone do grade final é multiplicativo e age com metade da força
    // nominal; estes valores tingem sem levantar pretos nem lavar altas luzes.
    #define STYLE_SPLIT_SHADOW vec3(0.05, 0.14, 0.22)
    #define STYLE_SPLIT_HIGH vec3(0.24, 0.15, 0.07)
    #define STYLE_SPLIT_STRENGTH 0.28
#elif YDREAM_COLOR_STYLE == 99
    #define ZENITH_SKY_RAIN_COLOR vec3(.62, .70, .86)
    #define HORIZON_SKY_RAIN_COLOR vec3(0.40, 0.40, 0.50)
    #define STYLE_CLOUD_TYPE 1
    #define CLOUD_VOL_STYLE 0
    #define WATER_COLOR_SOURCE 0
    #define YDREAM_WATER_TURBULENCE 1.05
    #define STYLE_REFLECTION 2
    #define STYLE_WATER_FRESNEL 3.0
    #define STYLE_FOAM 1
    #define STYLE_GLITTER 1
    #define STYLE_DEPTH_TINT 1.0
    #define STYLE_WATER_COLOR vec3(0.03, 0.20, 0.44)
    #define STYLE_STARS 1
    #define STYLE_AURORA 1
    #define STYLE_SHOOTING 1
    #define STYLE_SUN_DISK 1
    #define STYLE_SUN_HALO 0
    #define STYLE_HALO_MULT 1.0
    #define STYLE_LENS_FLARE 0
    #define STYLE_LETTERBOX 0
    #define STYLE_OUTLINES 0
    #define STYLE_CEL 0
    #define STYLE_NIGHT_LOOK 2
    #define STYLE_MOON_DISK 1
    #define STYLE_AERIAL 1
    #define STYLE_WETNESS 1
    #define STYLE_SKY_MODEL 0
    #define YDREAM_STYLE_EXPOSURE_MULT 1.0
    #define YDREAM_STYLE_SUN_MULT 1.0
    #define YDREAM_STYLE_MOON_MULT 1.0
    #define YDREAM_STYLE_SATURATION_MULT 1.0
    #define YDREAM_STYLE_CONTRAST_MULT 1.0
    #define YDREAM_STYLE_HAZE_MULT 1.0
    #define YDREAM_STYLE_BLOOM_MULT 1.0
    #define STYLE_CLOUD_GLOW_MULT 1.0
    #define STYLE_CLOUD_CONTRAST 1.0
    #define STYLE_SUN_GLOW 1.0
    #define STYLE_SUN_CORE 1.0
    #define STYLE_MOON_GLOW 1.0
    #define STYLE_TWILIGHT 1.0
    #define STYLE_VIGNETTE 0
    #define STYLE_GRAIN 0
    #define STYLE_VIBRANCE 0.0
    #define STYLE_SUN_RADIUS 3.1
    #define STYLE_MOON_RADIUS 3.3
    #define STYLE_FLARE_STRENGTH 1.0
    #define STYLE_ANAMORPHIC_MULT 0.7
    #define STYLE_BLOOM_TINT vec3(1.0)
    #define STYLE_TONEMAP 1
    #define STYLE_AMBIENT_MULT 1.0
    #define STYLE_GODRAY_MULT 1.0
    #define STYLE_GROUND_FOG 1
    #define STYLE_FOG_MULT 1.0
    #define STYLE_SPLIT_SHADOW vec3(0.0)
    #define STYLE_SPLIT_HIGH vec3(0.0)
    #define STYLE_SPLIT_STRENGTH 0.0
#endif

#ifndef STYLE_COOL_GRADE
    #define STYLE_COOL_GRADE 0.0
#endif

#if CLOUD_TYPE == 0
    #define V_CLOUDS STYLE_CLOUD_TYPE
#elif CLOUD_TYPE == 1
    #define V_CLOUDS 0
#elif CLOUD_TYPE == 2
    #define V_CLOUDS 1
#elif CLOUD_TYPE == 3
    #define V_CLOUDS 2
#elif CLOUD_TYPE == 5
    #define V_CLOUDS 1
    #define CLOUD_ROUNDED
#else
    #define V_CLOUDS 0
    #define CLOUDS_OFF
#endif

// Atmospherics: o mod desenha o proprio deck de nuvens, então as nuvens da
// shader saem de cena. CLOUD_SHADOWS_ON deriva de V_CLOUDS, logo as sombras
// de nuvem analíticas também desligam automaticamente.
#if ATMOSPHERICS_CLOUDS == 1
    #undef V_CLOUDS
    #define V_CLOUDS 0
    #define CLOUDS_OFF
#endif

// Passe que compõe as nuvens. AGORA É O COMPOSITE: a água (gbuffers_water e
// dh_water) renderiza DEPOIS do deferred segundo o Iris, então nuvens
// compostas no deferred eram apagadas pela água/terreno translúcido por cima.
#if V_CLOUDS != 0 && !defined UNKNOWN_DIM && !defined NO_CLOUDY_SKY && !defined NETHER_CLOSED_ACTIVE && (!defined NETHER || defined NETHER_COMPAT_CLOUDS)
    #define YDREAM_CLOUD_PASS
#endif

// Segunda camada: opcional nas opções, mas só efetiva em Alta+ e no Overworld
// com nuvens volumétricas. Abaixo de Alta o código novo nem é compilado.
#if CLOUD_UPPER_LAYER == 1 && YDREAM_QUALITY >= 3 && V_CLOUDS != 0 && ATMOSPHERICS_CLOUDS == 0 && !defined UNKNOWN_DIM && !defined THE_END && !defined NETHER && !defined NETHER_CLOSED_ACTIVE && !defined NO_CLOUDY_SKY && !defined NORTHSTAR_DIM && !defined NORTHSTAR_MOON && !defined NORTHSTAR_MARS && !defined NORTHSTAR_MERCURY && !defined NORTHSTAR_VENUS && !defined NORTHSTAR_ORBIT
    #define YDREAM_CLOUD_UPPER
#endif

#ifdef CLOUD_ROUNDED
    #define CLOUD_NOISE_BASE 0.00050
    #define CLOUD_SUP_SCALE 0.55
    #define CLOUD_INF_SCALE 0.50
#else
    #define CLOUD_NOISE_BASE 0.0002777777777777778
    #define CLOUD_SUP_SCALE 1.0
    #define CLOUD_INF_SCALE 1.0
#endif

#define CLOUD_NOISE_SCALE (CLOUD_NOISE_BASE * CLOUD_PATTERN_SCALE)
// Clear-sky cloud threshold. CLOUD_SPARSITY pushes it up, which grows the gaps
// between the clouds without changing the density of the clouds themselves.
#define CLOUD_BASE_UMBRAL (0.22 * CLOUD_SPARSITY)
// Fine detail weight used by the cloud field and by the cloud shadows, so the
// shadows follow the shape that is actually drawn in the sky.
#define CLOUD_DETAIL_WEIGHT (0.18 * CLOUD_DETAIL_STRENGTH)

// Volumetric cloud march. The density is integrated with emission/absorption
// (Beer-Lambert), so these are physical scales rather than look knobs:
//   CLOUD_EXTINCTION     optical depth per block of full density
//   CLOUD_SUN_EXTINCTION same, along the light ray (a bit higher: the sun path
//                        crosses more of the same column than the view path)
//   CLOUD_EROSION_*      3D billows that break the silhouette and the top
//   CLOUD_MARCH_MAX      farthest march distance; past it the cloud is already
//                        blended into the sky by CLOUD_AERIAL_DISTANCE
#define CLOUD_EROSION_SCALE (CLOUD_NOISE_SCALE * 3.0)
#define CLOUD_EROSION_AMOUNT (0.32 * CLOUD_DETAIL_STRENGTH)
#define CLOUD_EXTINCTION 0.022
// Escala opaca comum aos dois decks. Antes so a camada superior tinha 3x
// (para compensar a espessura menor); a inferior ficava translucida de perto.
#define CLOUD_DECK_DENSITY 3.0
#define CLOUD_SUN_EXTINCTION 0.026
#define CLOUD_MARCH_MAX 14000.0
// Fraction of CLOUD_MARCH_MAX where the ray result starts fading to sky, so the
// cap never becomes a visible band when the camera is inside a deck.
#define CLOUD_MARCH_FADE 0.60
// Longest path a grazing ray may travel inside the thin upper deck, in deck
// thicknesses. The lower deck gets the full CLOUD_MARCH_MAX; the upper deck is
// sampled densely over this shorter span instead of sparsely over 14 km.
#define CLOUD_UPPER_SPAN 16.0
// Step distribution: t = tEnter + span * pow(f, p). p > 1 packs samples near
// the camera, where a grazing ray crosses the whole layer.
#define CLOUD_STEP_POW 1.6
#define CLOUD_AERIAL_DISTANCE 7000.0
// Normalization range for the per-pixel cloud hit distance written to
// colortex6.g and read by the TAA reprojection (must cover CLOUD_MARCH_MAX).
#define CLOUD_REPROJECT_RANGE 16000.0
// Henyey-Greenstein forward lobe and how much of it replaces the isotropic
// phase. The lobe is what makes the silver lining exist at all.
#define CLOUD_PHASE_G 0.65
#define CLOUD_PHASE_STRENGTH 0.75

#if CLOUD_GROUND_SHADOWS > 0 && V_CLOUDS != 0 && !defined THE_END && !defined NETHER && !defined UNKNOWN_DIM
    #define CLOUD_SHADOWS_ON
#endif

#if YDREAM_COLOR_STYLE == 3 && !defined IMAGE_SHARPENING
    #define IMAGE_SHARPENING
#endif

#if STARS == 0
    #define YDREAM_STARS STYLE_STARS
#elif STARS == 1
    #define YDREAM_STARS 0
#else
    #define YDREAM_STARS 1
#endif

#if YDREAM_QUALITY == 5 && STARS != 1
    #undef YDREAM_STARS
    #define YDREAM_STARS 1
#endif

#if AURORA == 0
    #define YDREAM_AURORA STYLE_AURORA
#elif AURORA == 1
    #define YDREAM_AURORA 0
#else
    #define YDREAM_AURORA 1
#endif

#if YDREAM_QUALITY == 5 && AURORA != 1
    #undef YDREAM_AURORA
    #define YDREAM_AURORA 1
#endif

#if SHOOTING_STARS == 0
    #define YDREAM_SHOOTING STYLE_SHOOTING
#elif SHOOTING_STARS == 1
    #define YDREAM_SHOOTING 0
#else
    #define YDREAM_SHOOTING 1
#endif

#if YDREAM_QUALITY == 5 && SHOOTING_STARS != 1
    #undef YDREAM_SHOOTING
    #define YDREAM_SHOOTING 1
#endif

#if SUN_STYLE == 0
    #define YDREAM_SUN_DISK STYLE_SUN_DISK
#elif SUN_STYLE == 1
    #define YDREAM_SUN_DISK 0
#else
    #define YDREAM_SUN_DISK 1
#endif

#if SUN_HALO == 0
    #define YDREAM_SUN_HALO STYLE_SUN_HALO
#elif SUN_HALO == 1
    #define YDREAM_SUN_HALO 0
#else
    #define YDREAM_SUN_HALO 1
#endif

#if SUN_GLITTER == 0
    #define YDREAM_GLITTER STYLE_GLITTER
#elif SUN_GLITTER == 1
    #define YDREAM_GLITTER 0
#else
    #define YDREAM_GLITTER 1
#endif

#if YDREAM_QUALITY == 5 && SUN_GLITTER != 1
    #undef YDREAM_GLITTER
    #define YDREAM_GLITTER 1
#endif

#if AERIAL_PERSPECTIVE == 0
    #define AERIAL_STATE STYLE_AERIAL
#elif AERIAL_PERSPECTIVE == 1
    #define AERIAL_STATE 0
#else
    #define AERIAL_STATE 1
#endif

#if YDREAM_QUALITY == 5 && AERIAL_PERSPECTIVE != 1
    #undef AERIAL_STATE
    #define AERIAL_STATE 1
#endif

#if AERIAL_STATE == 1 && !defined THE_END && !defined NETHER && !defined UNKNOWN_DIM
    #define AERIAL_PERSPECTIVE_ON
#endif

#if WETNESS_EFFECTS == 0
    #define WETNESS_STATE STYLE_WETNESS
#elif WETNESS_EFFECTS == 1
    #define WETNESS_STATE 0
#else
    #define WETNESS_STATE 1
#endif

#if WETNESS_STATE == 1 && !defined THE_END && !defined NETHER && !defined UNKNOWN_DIM
    #define WETNESS_EFFECTS_ON
#endif

#if YDREAM_QUALITY > 1
    #define CLOUD_SELF_SHADOW
#endif

#if AURORA_COVERAGE == 0
    #define AURORA_AZ_OUTER 1.55
    #define AURORA_AZ_INNER 0.45
    #define AURORA_HEIGHT_MAX 0.85
    #if YDREAM_QUALITY <= 1
        #define AURORA_LAYERS 2
    #else
        #define AURORA_LAYERS 3
    #endif
#elif AURORA_COVERAGE == 1
    #define AURORA_AZ_OUTER 3.0
    #define AURORA_AZ_INNER 1.2
    #define AURORA_HEIGHT_MAX 0.95
    #if YDREAM_QUALITY <= 1
        #define AURORA_LAYERS 3
    #else
        #define AURORA_LAYERS 5
    #endif
#else
    #define AURORA_AZ_OUTER 3.05
    #define AURORA_AZ_INNER 1.8
    #define AURORA_HEIGHT_MAX 1.0
    #if YDREAM_QUALITY <= 1
        #define AURORA_LAYERS 4
    #else
        #define AURORA_LAYERS 7
    #endif
#endif

#if LENS_FLARE == 0
    #define YDREAM_LENS_FLARE STYLE_LENS_FLARE
#elif LENS_FLARE == 1
    #define YDREAM_LENS_FLARE 0
#else
    #define YDREAM_LENS_FLARE 1
#endif

#if YDREAM_QUALITY == 5 && LENS_FLARE == 0 && (YDREAM_COLOR_STYLE == 2 || YDREAM_COLOR_STYLE == 3)
    #undef YDREAM_LENS_FLARE
    #define YDREAM_LENS_FLARE 1
#endif

#if LETTERBOX == 0
    #define YDREAM_LETTERBOX STYLE_LETTERBOX
#elif LETTERBOX == 1
    #define YDREAM_LETTERBOX 0
#else
    #define YDREAM_LETTERBOX 1
#endif

#if CEL_SHADING == 0
    #define YDREAM_CEL STYLE_CEL
#elif CEL_SHADING == 1
    #define YDREAM_CEL 0
#else
    #define YDREAM_CEL 1
#endif

#if OUTLINES == 0
    #define YDREAM_OUTLINES STYLE_OUTLINES
#elif OUTLINES == 1
    #define YDREAM_OUTLINES 0
#else
    #define YDREAM_OUTLINES 1
#endif

#define ANAMORPHIC_STREAK_MULT (0.14 * STYLE_ANAMORPHIC_MULT)

#if NIGHT_LOOK == 0
    #define YDREAM_NIGHT_LOOK STYLE_NIGHT_LOOK
#else
    #define YDREAM_NIGHT_LOOK NIGHT_LOOK
#endif

#if MOON_STYLE == 0
    #define YDREAM_MOON_DISK STYLE_MOON_DISK
#elif MOON_STYLE == 1
    #define YDREAM_MOON_DISK 0
#else
    #define YDREAM_MOON_DISK 1
#endif

#if !defined THE_END && !defined NETHER && !defined UNKNOWN_DIM
    #define UNDERWATER_FX
#if WATER_CAUSTICS > 0 && YDREAM_QUALITY >= 2
    #define YDREAM_UW_CAUSTICS
#endif
#if UNDERWATER_SNOW > 0 && YDREAM_QUALITY >= 2
    #define YDREAM_UW_SNOW
#endif


#endif

// Tiers: 0-1 sem particulas; 2 so brasas; 3+ cinzas, wisps e shimmer.
#if defined NETHER && NETHER_EMBERS == 1 && YDREAM_QUALITY >= 2
    #define NETHER_EMBERS_ACTIVE
#endif

#if defined NETHER && NETHER_ASH == 1 && YDREAM_QUALITY >= 3
 #define NETHER_ASH_ACTIVE
#endif
#if defined NETHER && NETHER_SOUL_WISPS == 1 && YDREAM_QUALITY >= 3
 #define NETHER_SOUL_WISPS_ACTIVE
#endif

#if PBR_MODE > 0 && (defined GBUFFER_TERRAIN || defined GBUFFER_HAND || defined GBUFFER_ENTITIES || defined GBUFFER_BLOCK)
    #define PBR_ACTIVE
#endif

#if defined PBR_ACTIVE && PBR_MODE == 1 && POM_MODE == 1 && defined GBUFFER_TERRAIN
    #define POM_ACTIVE
#endif

#if GROUND_FOG == 0
    #define GROUND_FOG_STATE STYLE_GROUND_FOG
#elif GROUND_FOG == 1
    #define GROUND_FOG_STATE 0
#else
    #define GROUND_FOG_STATE 1
#endif

#if YDREAM_QUALITY == 5 && GROUND_FOG != 1
    #undef GROUND_FOG_STATE
    #define GROUND_FOG_STATE 1
#endif

#if GROUND_FOG_STATE == 1 && !defined THE_END && !defined NETHER && !defined UNKNOWN_DIM && defined FOG_ACTIVE
    #define GROUND_FOG_ON
#endif

#if VIGNETTE_MODE == 0
    #define YDREAM_STYLE_VIGNETTE STYLE_VIGNETTE
#elif VIGNETTE_MODE == 1
    #define YDREAM_STYLE_VIGNETTE 0
#else
    #define YDREAM_STYLE_VIGNETTE 1
#endif

#if FILM_GRAIN == 0
    #define YDREAM_GRAIN STYLE_GRAIN
#elif FILM_GRAIN == 1
    #define YDREAM_GRAIN 0
#else
    #define YDREAM_GRAIN 1
#endif

#if TONEMAP == 0
    #define YDREAM_TONEMAP STYLE_TONEMAP
#else
    #define YDREAM_TONEMAP TONEMAP
#endif

// ============================================================================
// Water reflection modes. SSR only runs in above-water water fragments.
// ============================================================================
#define WATER_REFLECTIONS 2 // [0 1 2 3 4]
#define WATER_REFLECTION_QUALITY 100 // [25 50 75 100 125]

#define WATER_REFLECT_FAST        (WATER_REFLECTIONS == 1)
#define WATER_REFLECT_BEAUTIFUL   (WATER_REFLECTIONS == 2)
#define WATER_REFLECT_CINEMATIC   (WATER_REFLECTIONS == 3)
#define WATER_REFLECT_ALTERNATIVE (WATER_REFLECTIONS == 4)

#if WATER_REFLECTION_QUALITY <= 25
    #define YDREAM_WATER_SSR_QSTEPS 12
#elif WATER_REFLECTION_QUALITY <= 50
    #define YDREAM_WATER_SSR_QSTEPS 16
#elif WATER_REFLECTION_QUALITY <= 75
    #define YDREAM_WATER_SSR_QSTEPS 20
#elif WATER_REFLECTION_QUALITY <= 100
    #define YDREAM_WATER_SSR_QSTEPS 24
#else
    #define YDREAM_WATER_SSR_QSTEPS 28
#endif

#if WATER_REFLECTIONS == 0 || WATER_REFLECTIONS == 1
    #define YDREAM_WATER_SSR_STEPS 0
#elif WATER_REFLECTIONS == 2
    // 8 passos davam ~5 blocos por amostra: o reflexo do terreno pulava o
    // alvo e saia em blocos quebrados.
    #define YDREAM_WATER_SSR_STEPS YDREAM_WATER_SSR_QSTEPS
#elif WATER_REFLECTIONS == 3
    #define YDREAM_WATER_SSR_STEPS (YDREAM_WATER_SSR_QSTEPS + 4)
#else
    #define YDREAM_WATER_SSR_STEPS 4
#endif

#if WATER_REFLECTIONS == 0
    #define WATER_REFLECT_STRENGTH 0.0
#elif WATER_REFLECTIONS == 1
    #define WATER_REFLECT_STRENGTH 0.30
#elif WATER_REFLECTIONS == 2
    #define WATER_REFLECT_STRENGTH 0.72
#elif WATER_REFLECTIONS == 3
    #define WATER_REFLECT_STRENGTH 0.88
#else
    #define WATER_REFLECT_STRENGTH 0.60
#endif

#define YDREAM_WATER_REFLECT_ACTIVE (WATER_REFLECTIONS > 0)

// Compatibilidade com arquivos antigos; o pipeline de buffer não é mais usado.
#define WATER_REFLECT_BUFFER 0
#define WATER_REFLECT_TARGET 10
#define REFLEX_INDEX 0.70
// Cristal/vidro ainda usa o tap inline de gaux1 (independente do modo da água).
#define REFLECTION 1

#if WATER_COLOR_PRESET == 1
    #define WATER_COLOR vec3(0.06, 0.24, 0.55)
#elif WATER_COLOR_PRESET == 2
    #define WATER_COLOR vec3(0.015, 0.10, 0.28)
#elif WATER_COLOR_PRESET == 3
    #define WATER_COLOR vec3(0.02, 0.30, 0.42)
#elif WATER_COLOR_PRESET == 4
    #define WATER_COLOR vec3(0.03, 0.26, 0.22)
#elif WATER_COLOR_PRESET == 5 || YDREAM_COLOR_STYLE == 99
    #define WATER_COLOR vec3(WATER_COLOR_R, WATER_COLOR_G, WATER_COLOR_B)
#else
    #define WATER_COLOR STYLE_WATER_COLOR
#endif

#define YDREAM_WATER_DEPTH_TINT (STYLE_DEPTH_TINT * WATER_DEPTH_TINT)

#if YDREAM_QUALITY == 0
    #define YDREAM_BLOOM_SAMPLES 1.5
    #define YDREAM_RAYMARCH_STEPS 12
    #define YDREAM_GODRAY_STEPS 3
    #define YDREAM_AOSTEPS 3
    #define YDREAM_AO_STRENGTH 0.50
    #define YDREAM_CLOUD_STEPS_AVG 4
#elif YDREAM_QUALITY == 1
    #define YDREAM_BLOOM_SAMPLES 2.0
    #define YDREAM_RAYMARCH_STEPS 18
    #define YDREAM_GODRAY_STEPS 4
    #define YDREAM_AOSTEPS 4
    #define YDREAM_AO_STRENGTH 0.60
    #define YDREAM_CLOUD_STEPS_AVG 6
#elif YDREAM_QUALITY == 3
    #define YDREAM_BLOOM_SAMPLES 4.0
    #define YDREAM_RAYMARCH_STEPS 32
    #define YDREAM_GODRAY_STEPS 10
    #define YDREAM_AOSTEPS 10
    #define YDREAM_AO_STRENGTH 0.80
    #define YDREAM_CLOUD_STEPS_AVG 16
    #define MATERIAL_GLOSS
    #define CLOUD_REFLECTION
#elif YDREAM_QUALITY == 4
    #define YDREAM_BLOOM_SAMPLES 4.0
    #define YDREAM_RAYMARCH_STEPS 48
    #define YDREAM_GODRAY_STEPS 12
    #define YDREAM_AOSTEPS 14
    #define YDREAM_AO_STRENGTH 0.85
    #define YDREAM_CLOUD_STEPS_AVG 22
    #define MATERIAL_GLOSS
    #define CLOUD_REFLECTION
#elif YDREAM_QUALITY == 5
    #define YDREAM_BLOOM_SAMPLES 18.0
    #define YDREAM_RAYMARCH_STEPS 80
    #define YDREAM_GODRAY_STEPS 40
    #define YDREAM_AOSTEPS 40
    #define YDREAM_AO_STRENGTH 0.96
    #define YDREAM_CLOUD_STEPS_AVG 80
    #define MATERIAL_GLOSS
    #define CLOUD_REFLECTION
    #define SCREENSHOT_MODE
#else
    #define YDREAM_BLOOM_SAMPLES 3.0
    #define YDREAM_RAYMARCH_STEPS 24
    #define YDREAM_GODRAY_STEPS 7
    #define YDREAM_AOSTEPS 6
    #define YDREAM_AO_STRENGTH 0.70
    #define YDREAM_CLOUD_STEPS_AVG 10
    #define MATERIAL_GLOSS
    #define CLOUD_REFLECTION
#endif

// Cloud reflections belong to the water reflection modes that reflect the
// scene (Beautiful/Cinematic/Alternative). OFF and Fast skip them without
// disabling the shared cloud include (still used by the Snell window).
#if defined CLOUD_REFLECTION && WATER_REFLECTIONS >= 2
    #define YDREAM_WATER_CLOUD_REFLECT
#endif


// 0 = off, 1 = TAA, 2 = ATAA, 3 = ATAA + FXAA, 4 = SMAA 1x, 5 = SMAA T2x
#if AA_MODE == 4
    #define AA_TYPE 0
    #define AA_SMAA 1
    #define AA_TEMPORAL 0
#elif AA_MODE == 5
    #define AA_TYPE 2
    #define AA_SMAA 1
    #define AA_TEMPORAL 1
#else
    #define AA_TYPE AA_MODE
    #define AA_SMAA 0
    #if AA_MODE > 0
        #define AA_TEMPORAL 1
    #else
        #define AA_TEMPORAL 0
    #endif
#endif
#if YDREAM_QUALITY == 5 || PERFORMANCE_MODE == 0
    #define PERF_PCT 100
#elif PERFORMANCE_MODE == 1
    #define PERF_PCT 85
#elif PERFORMANCE_MODE == 2
    #define PERF_PCT 65
#else
    #define PERF_PCT 45
#endif

#define PERF_STEPS(n, slider) int(max(1.0, floor((float(n) * float(PERF_PCT) * float(slider) + 5000.0) / 10000.0)))

#if PERFORMANCE_MODE >= 2 && YDREAM_QUALITY != 5
    #define BLOOM_SAMPLES min(YDREAM_BLOOM_SAMPLES, 2.0)
#else
    #define BLOOM_SAMPLES YDREAM_BLOOM_SAMPLES
#endif
#define RAYMARCH_STEPS PERF_STEPS(YDREAM_RAYMARCH_STEPS, PERF_REFLECTIONS)
#define GODRAY_STEPS PERF_STEPS(YDREAM_GODRAY_STEPS, PERF_GODRAYS)
#define AOSTEPS PERF_STEPS(YDREAM_AOSTEPS, PERF_AO)
#define AO_STRENGTH YDREAM_AO_STRENGTH

#if YDREAM_QUALITY == 0 || defined NETHER || defined THE_END || defined UNKNOWN_DIM
    #define YDREAM_RSM_GI 0
#else
    #define YDREAM_RSM_GI SS_GI
#endif

// Colored light is evaluated inline in terrain/entity/hand material shaders.
// It does not participate in the deferred screen-space lighting path.
#if COLORED_LIGHT > 0 && YDREAM_QUALITY != 0
    #define YDREAM_VOXEL_LIGHT 1
#else
    #define YDREAM_VOXEL_LIGHT 0
#endif

// Screen-space deferred helpers are used only by RSM global illumination.
#if YDREAM_RSM_GI > 0
    #define YDREAM_SS_ANY
#endif

#if YDREAM_RSM_GI == 2
    #define GI_TAPS 10
#else
    #define GI_TAPS 6
#endif

#if CLOUD_LIGHTING == 2 || (CLOUD_LIGHTING == 0 && (YDREAM_COLOR_STYLE == 2 || YDREAM_COLOR_STYLE == 3))
    #define CLOUD_LIGHT_ENHANCED
#endif
#define CLOUD_STEPS_AVG PERF_STEPS(YDREAM_CLOUD_STEPS_AVG, PERF_CLOUDS)
#define WATER_TURBULENCE YDREAM_WATER_TURBULENCE
#define VOL_LIGHT GODRAYS
#define CHEAP_GODRAY_SAMPLES 4


#if NETHER_FOG_DISTANCE == 1
    #define NETHER_SIGHT min(far * 0.6, 128.0)
#else
    #define NETHER_SIGHT far
#endif

#if NIGHT_SKY_COLOR == 1
    #define NIGHT_SKY_MULT vec3(0.88, 0.94, 1.12)
#elif NIGHT_SKY_COLOR == 2
    #define NIGHT_SKY_MULT vec3(0.35, 1.25, 1.05)
#elif NIGHT_SKY_COLOR == 3
    #define NIGHT_SKY_MULT vec3(1.45, 0.60, 1.05)
#elif NIGHT_SKY_COLOR == 4
    #define NIGHT_SKY_MULT vec3(0.65, 0.75, 1.0)
#else
    #define NIGHT_SKY_MULT vec3(1.0)
#endif

#if MOON_PHASE == 1
    #define MOON_PHASE_USED 0
#elif MOON_PHASE == 2
    #define MOON_PHASE_USED 7
#elif MOON_PHASE == 3
    #define MOON_PHASE_USED 6
#elif MOON_PHASE == 4
    #define MOON_PHASE_USED 5
#else
    #define MOON_PHASE_USED moonPhase
#endif

#if MOON_TINT == 1
    #define MOON_GLOW_COLOR vec3(0.45, 0.68, 1.0)
    #define MOON_DISK_COLOR vec3(0.78, 0.90, 1.0)
#elif MOON_TINT == 2
    #define MOON_GLOW_COLOR vec3(0.80, 0.84, 1.0)
    #define MOON_DISK_COLOR vec3(0.96, 0.97, 1.0)
#elif MOON_TINT == 3
    #define MOON_GLOW_COLOR vec3(1.0, 0.78, 0.50)
    #define MOON_DISK_COLOR vec3(1.0, 0.90, 0.72)
#elif MOON_TINT == 4
    #define MOON_GLOW_COLOR vec3(0.72, 0.58, 1.0)
    #define MOON_DISK_COLOR vec3(0.90, 0.84, 1.0)
#else
    #define MOON_GLOW_COLOR vec3(0.60, 0.70, 1.0)
    #define MOON_DISK_COLOR vec3(0.90, 0.94, 1.0)
#endif


// Moods nativos do Nether. Mood 0 usa exatamente a paleta antiga quando
// NETHER_MOOD_STRENGTH=1 e NETHER_EMBER_COLOR_MODE=0.
#if NETHER_MOOD == 1
    #define NETHER_MOOD_EMBER_BASE vec3(0.22, 0.62, 1.00)
    #define NETHER_MOOD_GLOW_BASE vec3(0.08, 0.32, 0.72)
    #define NETHER_MOOD_FOG_TINT vec3(0.55, 0.95, 1.35)
    #define NETHER_MOOD_LIGHT_TINT vec3(0.68, 1.00, 1.28)
    #define NETHER_MOOD_DENSITY 0.84
    #define NETHER_MOOD_HEAT 0.35
#elif NETHER_MOOD == 2
    #define NETHER_MOOD_EMBER_BASE vec3(1.00, 0.20, 0.14)
    #define NETHER_MOOD_GLOW_BASE vec3(0.78, 0.08, 0.10)
    #define NETHER_MOOD_FOG_TINT vec3(1.35, 0.60, 0.68)
    #define NETHER_MOOD_LIGHT_TINT vec3(1.26, 0.72, 0.84)
    #define NETHER_MOOD_DENSITY 1.12
    #define NETHER_MOOD_HEAT 1.15
#elif NETHER_MOOD == 3
    #define NETHER_MOOD_EMBER_BASE vec3(0.20, 0.95, 0.78)
    #define NETHER_MOOD_GLOW_BASE vec3(0.18, 0.48, 0.72)
    #define NETHER_MOOD_FOG_TINT vec3(0.60, 1.08, 1.18)
    #define NETHER_MOOD_LIGHT_TINT vec3(0.74, 1.08, 1.16)
    #define NETHER_MOOD_DENSITY 0.95
    #define NETHER_MOOD_HEAT 0.70
#else
    #define NETHER_MOOD_EMBER_BASE vec3(0.90, 0.35, 0.10)
    #define NETHER_MOOD_GLOW_BASE vec3(0.80, 0.25, 0.05)
    #define NETHER_MOOD_FOG_TINT vec3(1.0)
    #define NETHER_MOOD_LIGHT_TINT vec3(1.0)
    #define NETHER_MOOD_DENSITY 1.0
    #define NETHER_MOOD_HEAT 1.0
#endif

#if NETHER_EMBER_COLOR_MODE == 1
    #define NETHER_EMBER_COLOR vec3(0.20, 0.55, 1.0)
    #define NETHER_GLOW_COLOR vec3(0.10, 0.30, 0.70)
#elif NETHER_EMBER_COLOR_MODE == 2
    #define NETHER_EMBER_COLOR vec3(1.0, 0.18, 0.12)
    #define NETHER_GLOW_COLOR vec3(0.75, 0.10, 0.08)
#elif NETHER_EMBER_COLOR_MODE == 3
    #define NETHER_EMBER_COLOR vec3(0.15, 0.95, 0.80)
    #define NETHER_GLOW_COLOR vec3(0.08, 0.55, 0.50)
#elif NETHER_EMBER_COLOR_MODE == 4
    #define NETHER_EMBER_COLOR vec3(1.0, 0.80, 0.25)
    #define NETHER_GLOW_COLOR vec3(0.70, 0.45, 0.08)
#else
    #define NETHER_EMBER_COLOR mix(NETHER_MOOD_EMBER_BASE, vec3(0.90, 0.35, 0.10), 1.0 - NETHER_MOOD_STRENGTH)
    #define NETHER_GLOW_COLOR mix(NETHER_MOOD_GLOW_BASE, vec3(0.80, 0.25, 0.05), 1.0 - NETHER_MOOD_STRENGTH)
#endif
#define NETHER_FOG_TINT mix(vec3(1.0), NETHER_MOOD_FOG_TINT, NETHER_MOOD_STRENGTH)
#define NETHER_LIGHT_TINT mix(vec3(1.0), NETHER_MOOD_LIGHT_TINT, NETHER_MOOD_STRENGTH)
#define NETHER_DENSITY_MULT mix(1.0, NETHER_MOOD_DENSITY, NETHER_MOOD_STRENGTH)
#define NETHER_HEAT_MULT mix(1.0, NETHER_MOOD_HEAT, NETHER_MOOD_STRENGTH)

// Sombras das nuvens no chão usam a camada do Overworld (plano fixo).
#define CLOUD_SHADOW_PLANE_CENTER CLOUD_HEIGHT_OVERWORLD

#if defined NORTHSTAR_VENUS || defined NORTHSTAR_ORBIT_VENUS
    #define CLOUD_PLANE_CENTER CLOUD_HEIGHT_VENUS
    #define CLOUD_PLANE (CLOUD_HEIGHT_VENUS - 12000.0)
    #define CLOUD_PLANE_SUP (CLOUD_HEIGHT_VENUS + 13000.0)
#elif defined NORTHSTAR_MARS || defined NORTHSTAR_ORBIT_MARS
    #define CLOUD_PLANE_CENTER CLOUD_HEIGHT_MARS
    #define CLOUD_PLANE (CLOUD_HEIGHT_MARS - 10000.0)
    #define CLOUD_PLANE_SUP (CLOUD_HEIGHT_MARS + 10000.0)
#else
    #if defined NETHER
        #define CLOUD_PLANE_CENTER CLOUD_HEIGHT_NETHER
    #elif ATMOSPHERICS_CLOUDS == 1
        // Deck de nuvens do Create: Atmospherics (altura de nuvem vanilla).
        #define CLOUD_PLANE_CENTER 192.0
    #else
        #define CLOUD_PLANE_CENTER CLOUD_HEIGHT_OVERWORLD
    #endif
    #if CLOUD_VOL_STYLE == 1
        #define CLOUD_PLANE_SUP (CLOUD_PLANE_CENTER + 45.0)
        #define CLOUD_PLANE (CLOUD_PLANE_CENTER - 16.0)
    #else
        #define CLOUD_PLANE_SUP (CLOUD_PLANE_CENTER + 215.0)
        #define CLOUD_PLANE (CLOUD_PLANE_CENTER - 56.0)
    #endif
#endif

#define CLOUD_BASE_THICKNESS ((CLOUD_PLANE_SUP - CLOUD_PLANE_CENTER) * CLOUD_SUP_SCALE + (CLOUD_PLANE_CENTER - CLOUD_PLANE) * CLOUD_INF_SCALE)
// Topo maximo real da camada inferior (no estilo arredondado e menor que a
// faixa nominal CLOUD_PLANE_SUP porque CLOUD_SUP_SCALE < 1).
#define CLOUD_LOWER_TOP_Y (CLOUD_PLANE_CENTER + (CLOUD_PLANE_SUP - CLOUD_PLANE_CENTER) * CLOUD_SUP_SCALE)
#ifdef YDREAM_CLOUD_UPPER
    #define CLOUD_UPPER_BASE_Y (CLOUD_LOWER_TOP_Y + CLOUD_UPPER_GAP * CLOUD_BASE_THICKNESS)
    #define CLOUD_UPPER_THICKNESS_Y (CLOUD_UPPER_THICKNESS * CLOUD_BASE_THICKNESS)
    #define CLOUD_UPPER_TOP_Y (CLOUD_UPPER_BASE_Y + CLOUD_UPPER_THICKNESS_Y)
    // Centro vertical da lente da camada superior (base/topo variam por coluna).
    #define CLOUD_UPPER_MID_Y (CLOUD_UPPER_BASE_Y + CLOUD_UPPER_THICKNESS_Y * 0.5)
    #define CLOUD_VOLUME_TOP CLOUD_UPPER_TOP_Y
#else
    #define CLOUD_VOLUME_TOP CLOUD_PLANE_SUP
#endif

#define CLOUD_SPEED 0 // [0 1 2]

// Speeds are 1/3 of the old values: the layers now drift slowly like real
// wind instead of sliding across the sky. CLOUD_SPEED still scales it 1x/10x/100x.
// CLOUD_VOL_STYLE fica sempre em 0 nos estilos atuais: o ramo ==1 abaixo e a
// geometria compacta (CLOUD_PLANE_CENTER +/- ...) são legado morto, mantidos só
// para não quebrar overrides antigos de quem edita config.glsl.
#if CLOUD_VOL_STYLE == 1
    #if CLOUD_SPEED == 0
        #define CLOUD_HI_FACTOR 0.000462962962962963
        #define CLOUD_LOW_FACTOR 0.0000925925925925926
    #elif CLOUD_SPEED == 1
        #define CLOUD_HI_FACTOR 0.00462962962962963
        #define CLOUD_LOW_FACTOR 0.000925925925925926
    #elif CLOUD_SPEED == 2
        #define CLOUD_HI_FACTOR 0.0462962962962963
        #define CLOUD_LOW_FACTOR 0.00925925925925926
    #endif
#else
    #if CLOUD_SPEED == 0
        #define CLOUD_HI_FACTOR 0.0005555555555555556
        #define CLOUD_LOW_FACTOR 0.0000925925925925926
    #elif CLOUD_SPEED == 1
        #define CLOUD_HI_FACTOR 0.005555555555555556
        #define CLOUD_LOW_FACTOR 0.000925925925925926
    #elif CLOUD_SPEED == 2
        #define CLOUD_HI_FACTOR 0.05555555555555556
        #define CLOUD_LOW_FACTOR 0.00925925925925926
    #endif
#endif

// Per-bank variation of the cloud layer. A small bounded displacement, so banks
// wobble a little differently from each other while the layer keeps moving as one.
// 0 gives back the original uniform drift.
#define CLOUD_WIND_VARIATION 0.35 // [0.0 0.1 0.2 0.35 0.5 0.75 1.0]
#define CLOUD_WIND_AMP (0.05 * CLOUD_WIND_VARIATION)
#define CLOUD_WIND_SCALE (CLOUD_NOISE_SCALE * 0.35)
#define CLOUD_WIND_TIME 0.007 // [0.003 0.005 0.007 0.01 0.02]

// #define COLOR_BLINDNESS
#define COLOR_BLIND_MODE 0 // [0 1 2]

// 0.0 = a sombra segue 100% o sol e a lua reais. Qualquer valor diferente inclina
// o plano de luz do shadow map em relacao ao disco visivel no ceu.
const float sunPathRotation = 0.0; // [-40.0 -35.0 -30.0 -25.0 -20.0 -15.0 -10.0 -5.0 0.0 5.0 10.0 15.0 20.0 25.0 30.0 35.0 40.0]

#if AO == 0
    const float ambientOcclusionLevel = 0.7;
#else
    const float ambientOcclusionLevel = 0.0;
#endif

const float eyeBrightnessHalflife = 3.0;
const float centerDepthHalflife = 0.66;

#if defined DISTANT_HORIZONS
    #define TRANSITION_DH_SUP 0.05
    #define TRANSITION_DH_INF 0.90
#endif

#if YDREAM_RSM_GI > 0
    #define YDREAM_LIGHT_BUFFERS
#endif

#if METEOR_SHOWER == 1
    #define FUN_METEOR_EXTRA 5
    #define FUN_METEOR_RATE 3.0
#else
    #define FUN_METEOR_EXTRA 0
    #define FUN_METEOR_RATE 1.0
#endif
// Chuva e névoa somem dentro da camada superior de nuvens (ou do topo da
// camada inferior quando ela não está ativa), em vez de uma altura fixa.
#ifdef YDREAM_CLOUD_UPPER
    #define RAIN_FADE_START_Y CLOUD_UPPER_BASE_Y
#else
    #define RAIN_FADE_START_Y (CLOUD_PLANE_CENTER + 10.0)
#endif
#define RAIN_FADE_END_Y CLOUD_VOLUME_TOP
#define getAltitudeRain() (rainStrength * (1.0 - smoothstep(RAIN_FADE_START_Y, RAIN_FADE_END_Y, cameraPosition.y)))
#define getTerrainRain(worldY) (rainStrength * (1.0 - smoothstep(RAIN_FADE_START_Y, RAIN_FADE_END_Y, worldY)))