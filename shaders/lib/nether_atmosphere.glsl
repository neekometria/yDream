// Contrato de paridade ceu/nevoa do Nether (M5/M6/M7). Terreno vanilla, LOD
// do DH e Voxy chamam estas funcoes; divergencia aqui vira faixa na borda do
// LOD. Mood 0 = paleta da v0.6.
#ifndef YD_NETHER_ATMOSPHERE
#define YD_NETHER_ATMOSPHERE

#include "/lib/nether_fog.glsl"
#include "/lib/mythic_common.glsl"

// fogColor e frameTimeCounter sao declarados pelo TU antes deste include
// (color_utils_nether e os programas que animam a atmosfera).
vec3 ydSkyFogColor(vec3 worldDir) {
    return netherFog(fogColor);
}

vec3 ydSkyBase(vec3 worldDir) {
    return ydSkyFogColor(worldDir);
}

// Extincao do meio para o termo de calor. A densidade por altura entra no
// fator de nevoa (opacidade), nao na extincao: o calor continua por distancia,
// entao a curva do mood 0 nao muda.
vec3 ydMediumExtinction(vec3 worldDir) {
    return vec3(0.004);
}

// Densidade em duas camadas: pesada abaixo de ~30, fina e seca acima de ~64.
float ydNetherDensity(float worldY) {
    float low = exp(-max(worldY - 30.0, 0.0) * 0.045);
    float high = exp(-max(worldY - 64.0, 0.0) * 0.018);
    return min(low + 0.15 * high, 1.0);
}

// N1 — Respiracao do Subsolo. Ruido de baixa frequencia (nao senoide obvia)
// com periodo de 180-300 s. Modula so densidade, brilho distante e brasas.
// frameTimeCounter e o relogio comum do prepare/composite/terreno/Voxy.
float ydNetherBreath(float time) {
    #if NETHER_BREATH == 1
        float period = mix(180.0, 300.0, ydHash12(vec2(7.0, NETHER_MOOD)));
        float slow = ydSlowNoise(time / period, 3.7);
        float detail = ydSlowNoise(time / (period * 0.37), 9.2);
        return 1.0 + NETHER_BREATH_STRENGTH * ((slow * 0.75 + detail * 0.25) - 0.5) * 0.20;
    #else
        return 1.0;
    #endif
}

float ydNetherBreathAmount(float time) {
    return clamp((ydNetherBreath(time) - 1.0) / 0.10, -1.0, 1.0);
}

// Fator de nevoa do Nether. Chunk vanilla, LOD do DH e Voxy chamam ESTA
// funcao com a mesma distancia e a mesma altura de mundo, senao a opacidade
// muda na borda do LOD. NETHER_HEIGHT_FOG = 0 devolve a curva plana.
// A camada de altura e presa a distancia ABSOLUTA: com DH o alcance e o do
// LOD (centenas de blocos), e o `d` normalizado engoliria a nevoa perto.
float ydNetherFogFactor(float distance, float sight, float worldY, float time) {
    float d = clamp(distance / max(sight, 1.0), 0.0, 1.0);
    float density = ydNetherDensity(worldY) * ydNetherBreath(time) * NETHER_DENSITY_MULT;
    float mist = density * smoothstep(16.0, 96.0, distance) * float(NETHER_HEIGHT_FOG);
    return 1.0 - (1.0 - pow(d, 1.6)) * (1.0 - mist * 0.5);
}

// Cor do meio antes da neblina de calor: e o alvo da mistura de nevoa.
vec3 ydMediumColor(vec3 rawFog) {
    return netherFog(rawFog);
}

// Neblina de calor: cinza escuro neutro por cima da nevoa, presa a
// distancia. Ela tem opacidade propria, entao NAO pode ser dobrada no alvo:
// o fator de nevoa e esticado pelo alcance do DH e engoliria o termo.
// Mesma formula no chunk vanilla, no LOD e no Voxy (paridade).
vec3 ydMediumHeat(vec3 color, float distance, vec3 rawFog) {
    float gray = dot(netherFog(rawFog), vec3(0.2126, 0.7152, 0.0722)) * 1.15;
    float amount = NETHER_HEAT_FOG * NETHER_HEAT_MULT * (1.0 - exp(-distance * ydMediumExtinction(vec3(0.0)).x));
    return mix(color, vec3(gray), amount);
}

// Vento compartilhado pelas tres camadas de N3. A direcao muda devagar e
// vem de dois ruidos, nunca de um angulo girando em LFO.
vec3 ydNetherWind(float time) {
    float angle = ydSlowNoise(time * 0.008, 1.3) * 6.28318530718;
    float gust = 0.55 + 0.45 * ydSlowNoise(time * 0.021, 4.9);
    return vec3(cos(angle), 0.22 + 0.18 * ydSlowNoise(time * 0.013, 8.1), sin(angle)) * gust;
}

// N4 — Ceu. O contrato de cor e o mesmo para o terreno e para o ceu; as
// estruturas abaixo sao o fullSky do prepare (nunca o fogSky, senao o
// terreno receberia teto/sigilos como se fossem nevoa).
// Teto de basalto em silhueta: rampa vertical + quebras de ruido. Fica
// atras das brasas, mas e opaco o bastante para esconder qualquer estrela.
vec3 ydNetherRoofSky(vec3 worldDir, float skyElevation, float time, vec3 baseSky) {
    vec3 sky = baseSky;
    float overhead = smoothstep(-0.05, 0.55, skyElevation);
    float strata = ydNoise3(worldDir * 3.2 + vec3(0.0, time * 0.002, 0.0));
    float cracks = smoothstep(0.62, 0.86, ydNoise3(worldDir * 8.5 + vec3(17.0)));
    vec3 basalt = mix(vec3(0.006, 0.005, 0.007), vec3(0.020, 0.013, 0.012), strata);
    basalt += NETHER_GLOW_COLOR * cracks * 0.018 * (0.6 + 0.4 * ydNetherBreath(time));
    return mix(sky, basalt, overhead);
}

// Vazio de brasas: bandas de cinza, brilho de horizonte e aurora de calor.
vec3 ydNetherOpenSky(vec3 worldDir, float skyElevation, float time, vec3 baseSky) {
    vec3 sky = baseSky;

    vec3 wind = ydNetherWind(time);
    float bandCoord = dot(worldDir, normalize(vec3(0.35, 0.20, 0.92))) * 3.4
        + ydNoise3(worldDir * 2.1 + wind * time * 0.012) * 0.55;
    float bands = 0.5 + 0.5 * sin(bandCoord * 6.28318530718);
    bands = smoothstep(0.30, 0.85, bands) * (1.0 - smoothstep(0.05, 0.85, abs(skyElevation)));
    sky += mix(NETHER_GLOW_COLOR, NETHER_EMBER_COLOR, 0.35) * bands * 0.020 * NETHER_SKY_DEPTH;

    float horizonGlow = pow(1.0 - clamp(abs(skyElevation), 0.0, 1.0), 4.0);
    sky += NETHER_GLOW_COLOR * horizonGlow * (0.05 * NETHER_HAZE_GLOW + 0.035 * NETHER_OPEN_GLOW);
    sky *= 1.0 + ydNetherBreathAmount(time) * 0.06;
    return sky;
}

// N10 — Sigilos: constelacoes de brasa, so no ceu aberto. Grade 3D estavel
// (sem projecao equirretangular), apagada por distancia angular e pulsando
// devagar. Desligado por padrao; o padrao conservador e P2.
vec3 ydNetherSigils(vec3 worldDir, float pixelAngle, float time) {
    #if NETHER_SIGILS == 1
        vec3 coord = worldDir * 22.0;
        vec3 cell = floor(coord);
        float seed = ydHash13(cell);
        vec3 local = fract(coord) - 0.5;
        float core = 1.0 - smoothstep(0.02, 0.16 + pixelAngle * 18.0, length(local));
        float presence = smoothstep(0.88, 0.985, seed);
        float pulse = 0.72 + 0.28 * ydSlowNoise(time * 0.06 + seed * 19.0, 5.5);
        return NETHER_EMBER_COLOR * core * presence * pulse * 0.32 * NETHER_SKY_DEPTH;
    #else
        return vec3(0.0);
    #endif
}

// N3 — Uma camada de particulas sobre uma direcao de ceu. O raio nunca fica
// menor que o angulo do pixel, senao a particula vira subpixel e cintila no
// TAA/FXAA; a oclusao por profundidade vive no composite, que conhece a cena.
vec3 ydNetherParticleLayer(
    vec3 worldDir, vec3 wind, float time, float scale,
    float speed, float size, float pixelAngle
) {
    vec3 coord = worldDir * scale + wind * (time * speed);
    // A coordenada vertical separada faz a cinza subir sem cisalhar a grade.
    coord.y += time * speed * 0.65;
    vec3 cell = floor(coord);
    vec3 local = fract(coord) - 0.5;
    float seed = ydHash13(cell);
    float radius = max(size, pixelAngle * scale * 0.75);
    float mote = 1.0 - smoothstep(0.0, radius, length(local));
    return vec3(mote, seed, radius);
}

// N5 — Sussurros de Alma: pequenos wisps frios ancorados nas proximidades de
// emissivos de alma. A mascara vem do azul ja visivel na tela e da luz
// colorida local (campo voxel); nenhum dos dois detecta bioma.
vec3 ydNetherSoulWisps(vec3 worldDir, float time, float soulSignal, float pixelAngle) {
    #if NETHER_SOUL_WISPS == 1
        vec3 wind = ydNetherWind(time);
        vec3 layer = ydNetherParticleLayer(worldDir, wind, time, 18.0, 0.11, 0.10, pixelAngle);
        float wisp = smoothstep(0.78, 0.95, layer.g) * layer.r;
        float breath = 0.70 + 0.30 * ydSlowNoise(time * 0.18 + layer.g * 17.0, 2.4);
        vec3 color = mix(vec3(0.16, 0.58, 0.95), vec3(0.42, 0.92, 1.0), layer.g);
        return color * wisp * breath * soulSignal * 0.55;
    #else
        return vec3(0.0);
    #endif
}

#endif