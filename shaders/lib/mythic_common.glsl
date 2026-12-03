// Fundacao da atmosfera mitica (M5): um contrato, duas dimensoes.
// Toda cor de ceu/nevoa sai de ydSkyBase()/ydSkyFogColor() por dimensao,
// e o terreno vanilla, o LOD do DH e o Voxy chamam a mesma funcao. O que
// muda por mood entra nessas funcoes: 0 preserva o visual da v0.6.
// As fases lentas e o noise compartilhado entraram com as camadas de M7.
#ifndef YD_MYTHIC_COMMON
#define YD_MYTHIC_COMMON

#if defined NETHER
 #define YD_MOOD NETHER_MOOD
#elif defined THE_END
 #define YD_MOOD END_MOOD
#else
 #define YD_MOOD 0
#endif

// Hash/noise proprios: dither.glsl nao e incluido em todos os TUs que usam
// a atmosfera (fog vertex, DH, Voxy). Nomes yd* evitam colisao com sky.glsl.
float ydHash12(vec2 point) {
    vec3 p3 = fract(vec3(point.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float ydHash13(vec3 point) {
    point = fract(point * 0.1031);
    point += dot(point, point.zyx + 31.32);
    return fract((point.x + point.y) * point.z);
}

float ydNoise3(vec3 point) {
    vec3 cell = floor(point);
    vec3 f = fract(point);
    f = f * f * (3.0 - 2.0 * f);

    float n000 = ydHash13(cell);
    float n100 = ydHash13(cell + vec3(1.0, 0.0, 0.0));
    float n010 = ydHash13(cell + vec3(0.0, 1.0, 0.0));
    float n110 = ydHash13(cell + vec3(1.0, 1.0, 0.0));
    float n001 = ydHash13(cell + vec3(0.0, 0.0, 1.0));
    float n101 = ydHash13(cell + vec3(1.0, 0.0, 1.0));
    float n011 = ydHash13(cell + vec3(0.0, 1.0, 1.0));
    float n111 = ydHash13(cell + vec3(1.0, 1.0, 1.0));

    return mix(
        mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y),
        mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y),
        f.z
    );
}

// Ruido de baixa frequencia para ciclos que nao podem parecer um LFO senoidal.
float ydSlowNoise(float time, float seed) {
    float cell = floor(time);
    float f = fract(time);
    f = f * f * (3.0 - 2.0 * f);
    return mix(ydHash12(vec2(cell, seed)), ydHash12(vec2(cell + 1.0, seed)), f);
}

#endif