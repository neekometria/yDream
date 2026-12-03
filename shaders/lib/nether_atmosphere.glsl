// Contrato de paridade ceu/nevoa do Nether (M5). Terreno vanilla, LOD do
// DH e Voxy chamam estas funcoes; divergencia aqui vira faixa na borda do
// LOD. Mood 0 = visual da v0.6; a nevoa de altura de M6 entra no corpo.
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

// Extincao do meio: hoje so o termo de calor, sem dependencia de direcao.
// M6 troca o corpo por densidade/altura e o contrato continua o mesmo.
vec3 ydMediumExtinction(vec3 worldDir) {
 return vec3(0.004);
}

// Nevoa de calor: cinza escuro neutro, para tirar a saturacao do horizonte.
// Chunk vanilla, LOD do DH e Voxy chamam ESTA funcao com a mesma distancia,
// senao aparece uma faixa na borda do DH.
vec3 netherHeatFog(vec3 color, float distance, vec3 rawFog) {
 float gray = dot(netherFog(rawFog), vec3(0.2126, 0.7152, 0.0722)) * 1.15;
 float amount = NETHER_HEAT_FOG * (1.0 - exp(-distance * ydMediumExtinction(vec3(0.0)).x));
 return mix(color, vec3(gray), amount);
}

#endif