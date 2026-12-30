#version 120
#extension GL_ARB_shader_texture_lod : enable

#define THE_END

#include "/lib/config.glsl"

uniform float far;

varying vec4 vColor;
varying float vIsWater;
varying vec3 vRelPos;

void main() {

    if (vIsWater > 0.5) discard;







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
