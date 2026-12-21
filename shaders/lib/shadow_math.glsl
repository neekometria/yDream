#ifndef SHADOW_MATH_GLSL
#define SHADOW_MATH_GLSL

// Transformação e bias do shadow map compartilhados entre caster (shadow.vsh,
// dh_shadow.vsh), receptor (get_shadow_pos) e volumétricos. Se divergirem, a
// sombra cai no lugar errado ou some.
#define SHADOW_Z_SCALE 0.2
#define SHADOW_Z_BIAS 0.0002

float get_shadow_distortion(vec2 pos) {
    return length(pos) * SHADOW_DIST + (1.0 - SHADOW_DIST);
}

vec4 get_shadow_clip(vec4 clipPos) {
    clipPos.xy /= get_shadow_distortion(clipPos.xy);
    clipPos.z *= SHADOW_Z_SCALE;
    return clipPos;
}

#endif
