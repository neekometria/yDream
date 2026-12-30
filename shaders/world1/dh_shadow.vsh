#version 120
#extension GL_ARB_shader_texture_lod : enable

#define THE_END

#include "/lib/config.glsl"
#include "/lib/shadow_math.glsl"

varying vec4 vColor;
varying float vIsWater;
varying vec3 vRelPos;

void main() {
    vColor = gl_Color;
    vIsWater = (dhMaterialId == DH_BLOCK_WATER) ? 1.0 : 0.0;






    vec4 relPos = gl_Vertex;
    vRelPos = relPos.xyz;

    gl_Position = get_shadow_clip(gl_ModelViewProjectionMatrix * relPos);
}
