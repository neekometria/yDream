#include "/lib/shadow_math.glsl"

#define diagonal3(m) vec3((m)[0].x, (m)[1].y, m[2].z)

vec3 get_shadow_pos(vec3 shadowPos) {
    shadowPos = mat3(shadowModelView) * shadowPos + shadowModelView[3].xyz;
    shadowPos = diagonal3(shadowProjection) * shadowPos + shadowProjection[3].xyz;

    shadowPos.xy /= get_shadow_distortion(shadowPos.xy);
    shadowPos.z *= SHADOW_Z_SCALE;

    return shadowPos * 0.5 + 0.5;
}
