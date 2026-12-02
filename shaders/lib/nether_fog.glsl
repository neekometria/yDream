// Cor alvo da nevoa do Nether. O terreno vanilla e o LOD do Distant Horizons
// chamam esta funcao: qualquer diferenca de cor ou de curva vira uma faixa
// visivel na borda do DH.
#ifndef YDREAM_NETHER_FOG_INCLUDED
#define YDREAM_NETHER_FOG_INCLUDED

#if YDREAM_COLOR_STYLE == 0
    #define NETHER_FOG_LUMA 0.060
#elif YDREAM_COLOR_STYLE == 2 || YDREAM_COLOR_STYLE == 3
    #define NETHER_FOG_LUMA 0.062
#else
    #define NETHER_FOG_LUMA 0.080
#endif

vec3 netherHue(vec3 rawFog) {
    float rawLuma = max(dot(rawFog, vec3(0.2126, 0.7152, 0.0722)), 0.004);
    return clamp(rawFog / rawLuma, vec3(0.20), vec3(4.0));
}

vec3 netherFog(vec3 rawFog) {
    return mix(vec3(1.0), netherHue(rawFog), 0.80) * NETHER_FOG_LUMA;
}

// Nevoa de calor: cinza escuro neutro, para tirar a saturacao do horizonte.
// Chunk vanilla, LOD do DH e Voxy chamam ESTA funcao com a mesma distancia,
// senao aparece uma faixa na borda do DH.
vec3 netherHeatFog(vec3 color, float distance, vec3 rawFog) {
    float gray = dot(netherFog(rawFog), vec3(0.2126, 0.7152, 0.0722)) * 1.15;
    float amount = NETHER_HEAT_FOG * (1.0 - exp(-distance * 0.004));
    return mix(color, vec3(gray), amount);
}

#endif
