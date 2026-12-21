#version 120
#extension GL_ARB_shader_texture_lod : enable

#define THE_END

#include "/lib/config.glsl"

uniform float far;

varying vec4 vColor;
varying float vIsWater;
varying vec3 vRelPos;

void main() {
    // Water LODs must not cast a hard opaque shadow, matching shadow.fsh.
    if (vIsWater > 0.5) discard;

    // Sem caster LOD valido nada e escrito no shadow map:
    // - DH_SHADOWS=0/DH_SHADOW_STRENGTH=0: LOD nao projeta.
    // - Dentro do render distance vanilla (far): o LOD e uma malha grosseira
    //   sobre o mesmo chao que o vanilla ja sombreia; deixa-lo escrever aqui
    //   e a origem das manchas/faixas na neve.
    // - Alem de min(DH_SHADOW_DISTANCE, SHADOW_DISTANCE): fora do alcance.
    float dhShadowRange = min(float(DH_SHADOW_DISTANCE), float(SHADOW_DISTANCE));
    float dhDist = length(vRelPos.xz);
    if (DH_SHADOWS == 0 || DH_SHADOW_STRENGTH <= 0.0 || dhDist < far || dhDist > dhShadowRange) discard;

    #ifdef COLORED_SHADOW
        /* DRAWBUFFERS:0 */
        gl_FragData[0] = vec4(vColor.rgb, 1.0);
    #else
        /* DRAWBUFFERS:0 */
        gl_FragData[0] = vec4(1.0);
    #endif
}
