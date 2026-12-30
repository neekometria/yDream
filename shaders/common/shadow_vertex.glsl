#include "/lib/config.glsl"
#include "/lib/shadow_math.glsl"

uniform mat4 shadowProjection;
uniform mat4 shadowProjectionInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowModelViewInverse;

#if YDREAM_VOXEL_LIGHT > 0








    uniform vec3 cameraPosition;
    #include "/common/voxel_voxelize.glsl"
    uniform int renderStage;
#endif

varying vec2 texcoord;
varying float is_noshadow;

#if YDREAM_RSM_GI > 0
    varying vec4 tintColor;
    varying vec3 worldRelPos;
#endif

#ifdef COLORED_SHADOW
    varying float is_water;
#endif

attribute vec4 mc_Entity;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;

    #if YDREAM_RSM_GI > 0
        tintColor = gl_Color;
    #endif

    vec4 position = shadowModelViewInverse * shadowProjectionInverse * gl_ModelViewProjectionMatrix * gl_Vertex;
    gl_Position = shadowProjection * shadowModelView * position;

    #if YDREAM_RSM_GI > 0
        worldRelPos = position.xyz;
    #endif

    #if YDREAM_VOXEL_LIGHT > 0



        if (renderStage == MC_RENDER_STAGE_TERRAIN_SOLID ||
            renderStage == MC_RENDER_STAGE_TERRAIN_TRANSLUCENT ||
            renderStage == MC_RENDER_STAGE_TERRAIN_CUTOUT ||
            renderStage == MC_RENDER_STAGE_TERRAIN_CUTOUT_MIPPED) {
            uint ydCode = YD_VOXEL_OPAQUE;

            if (mc_Entity.x == ENTITY_EMMISIVE || mc_Entity.x == ENTITY_S_EMMISIVE || mc_Entity.x == ENTITY_NO_SHADOW_FIRE) {
                ydCode = ydreamEmitterCode(0u);
            } else if (mc_Entity.x == ENTITY_E_SOUL || mc_Entity.x == ENTITY_F_EMMISIVE) {
                ydCode = ydreamEmitterCode(1u);
            } else if (mc_Entity.x == ENTITY_E_REDSTONE) {
                ydCode = ydreamEmitterCode(2u);
            } else if (mc_Entity.x == ENTITY_E_SEA) {
                ydCode = ydreamEmitterCode(3u);
            } else if (mc_Entity.x == ENTITY_E_OCHRE) {
                ydCode = ydreamEmitterCode(4u);
            } else if (mc_Entity.x == ENTITY_E_VERDANT) {
                ydCode = ydreamEmitterCode(5u);
            } else if (mc_Entity.x == ENTITY_E_PEARL) {
                ydCode = ydreamEmitterCode(6u);
            } else if (mc_Entity.x == ENTITY_E_VOID) {
                ydCode = ydreamEmitterCode(7u);
            } else if (mc_Entity.x == ENTITY_WATER || mc_Entity.x == ENTITY_STAINED ||
                       mc_Entity.x == ENTITY_LEAVES || mc_Entity.x == ENTITY_VINES ||
                       mc_Entity.x == ENTITY_SMALLGRASS || mc_Entity.x == ENTITY_LOWERGRASS ||
                       mc_Entity.x == ENTITY_UPPERGRASS || mc_Entity.x == ENTITY_SMALLENTS ||
                       mc_Entity.x == ENTITY_SMALLENTS_NW) {


                ydCode = 1u;
            } else {


                #ifdef IRIS_FEATURE_BLOCK_EMISSION_ATTRIBUTE
                    float sourceLevel = floor(at_midBlock.w + 0.5);
                    if (sourceLevel >= 1.0) {
                        ydCode = ydreamEmitterCodeAt(0u, sourceLevel);
                    }
                #endif
            }



            if ((gl_VertexID & 3) == 0) {
                ydreamVoxelize(gl_Vertex, at_midBlock, ydCode);
            }
        }
    #endif

    gl_Position = get_shadow_clip(gl_Position);

    is_noshadow = 0.0;



    if (mc_Entity.x == ENTITY_NO_SHADOW_FIRE || mc_Entity.x == ENTITY_F_EMMISIVE || mc_Entity.x == ENTITY_SNOW_LAYER || mc_Entity.x == ENTITY_NO_SHADOW_SMALL) {
        is_noshadow = 1.0;
    }

    #ifdef COLORED_SHADOW
        is_water = 0.0;

        if(mc_Entity.x == ENTITY_WATER) {
            is_water = 1.0;
        }
    #endif
}
