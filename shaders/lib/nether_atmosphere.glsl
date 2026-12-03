// Contrato de paridade ceu/nevoa do Nether (M5). Terreno vanilla, LOD do
// DH e Voxy chamam estas funcoes; divergencia aqui vira faixa na borda do
// LOD. Mood 0 = paleta da v0.6; a nevoa de altura de M6 mora nestas funcoes.
#ifndef YD_NETHER_ATMOSPHERE
#define YD_NETHER_ATMOSPHERE

#include "/lib/nether_fog.glsl"

// fogColor e declarado pelo TU antes deste include (color_utils_nether,
// solid_dh_blocks_fragment).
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

// Fator de nevoa do Nether. Chunk vanilla, LOD do DH e Voxy chamam ESTA
// funcao com a mesma distancia e a mesma altura de mundo, senao a opacidade
// muda na borda do LOD. NETHER_HEIGHT_FOG = 0 devolve a curva plana.
float ydNetherFogFactor(float distance, float sight, float worldY) {
 float d = clamp(distance / max(sight, 1.0), 0.0, 1.0);
 float mist = ydNetherDensity(worldY) * smoothstep(0.02, 0.35, d) * float(NETHER_HEIGHT_FOG);
 return 1.0 - (1.0 - pow(d, 1.6)) * (1.0 - mist * 0.5);
}

// Cor do meio a uma distancia: nevoa base + calor no proprio alvo, para o
// finalcolor fazer uma mistura so. Antes o calor era uma segunda passada de
// cor, que tambem puxava para o cinza o que ainda nao era nevoa.
vec3 ydMediumColor(vec3 rawFog, float distance) {
 vec3 fog = netherFog(rawFog);
 float gray = dot(fog, vec3(0.2126, 0.7152, 0.0722)) * 1.15;
 float amount = NETHER_HEAT_FOG * (1.0 - exp(-distance * ydMediumExtinction(vec3(0.0)).x));
 return mix(fog, vec3(gray), amount);
}

#endif