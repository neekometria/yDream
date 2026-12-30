









layout (local_size_x = 8, local_size_y = 8, local_size_z = 8) in;
const ivec3 workGroups = ivec3(12, 12, 12);

#include "/lib/config.glsl"
#include "/lib/voxel_world_id.glsl"

uniform usampler3D ydVoxelSampler;
layout (rgba16f) writeonly uniform image3D ydField;
layout (rgba16f) writeonly uniform image3D ydFieldCopy;
uniform sampler3D ydFieldSampler;
uniform sampler3D ydFieldCopySampler;

uniform int frameCounter;
uniform vec3 ydCameraPosition;
uniform vec3 ydCameraPrev;

uniform int heldItemId;
uniform int heldItemId2;

const uint YD_VOXEL_OPAQUE = 2u;
const uint YD_VOXEL_EMITTER_BASE = 32u;
const uint YD_VOXEL_EMITTER_END = 151u;

bool ydIsEmitter(uint code) {
    return code >= YD_VOXEL_EMITTER_BASE && code <= YD_VOXEL_EMITTER_END;
}

float ydEmitterLevel(uint code) {
    uint packedLevel = (code - YD_VOXEL_EMITTER_BASE) % 15u;
    return float(packedLevel + 1u) / 15.0;
}

vec3 ydEmitterTint(uint code) {
    uint tintIndex = (code - YD_VOXEL_EMITTER_BASE) / 15u;
    if (tintIndex == 0u) { return vec3(1.00, 0.60, 0.26); }
    if (tintIndex == 1u) { return vec3(0.22, 0.70, 1.00); }
    if (tintIndex == 2u) { return vec3(1.00, 0.16, 0.08); }
    if (tintIndex == 3u) { return vec3(0.55, 0.95, 1.00); }
    if (tintIndex == 4u) { return vec3(1.00, 0.78, 0.28); }
    if (tintIndex == 5u) { return vec3(0.45, 1.00, 0.38); }
    if (tintIndex == 6u) { return vec3(1.00, 0.52, 0.88); }
    if (tintIndex == 7u) { return vec3(0.62, 0.38, 1.00); }
    return vec3(1.0, 0.60, 0.26);
}







float ydEmitterBoost(uint tintIndex) {
    if (tintIndex == 0u) { return 1.0; }
    if (tintIndex == 1u) { return 1.6; }
    if (tintIndex == 2u) { return 2.0; }
    return 1.3;
}

bool ydIsOpen(uint code) {
    return code == 0u || code == 1u;
}

bool ydCanSupply(uint code) {
    return ydIsOpen(code) || ydIsEmitter(code);
}

bool ydInVolume(ivec3 p) {
    return all(greaterThanEqual(p, ivec3(0))) && all(lessThan(p, ivec3(96, 96, 96)));
}

uint ydVoxelAt(ivec3 p) {
    if (!ydInVolume(p)) {
        return YD_VOXEL_OPAQUE;
    }
    return texelFetch(ydVoxelSampler, p, 0).r;
}

vec3 ydFieldAt(sampler3D field, ivec3 p) {
    if (!ydInVolume(p)) {
        return vec3(0.0);
    }

    vec4 sampleValue = texelFetch(field, p, 0);
    float sampleWorldId = mod(sampleValue.a, 16.0);
    if (abs(sampleWorldId - YD_WORLD_ID) > 0.25) {
        return vec3(0.0);
    }

    return max(sampleValue.rgb, vec3(0.0));
}

vec3 ydPropagate(sampler3D field, ivec3 previousPos, ivec3 currentPos, float attenuation) {
    const ivec3 directions[6] = ivec3[6](
        ivec3( 1, 0, 0), ivec3(-1, 0, 0),
        ivec3( 0, 1, 0), ivec3( 0,-1, 0),
        ivec3( 0, 0, 1), ivec3( 0, 0,-1)
    );

    vec3 best = vec3(0.0);
    float attenuation2 = attenuation * attenuation;

    for (int i = 0; i < 6; i++) {
        ivec3 direction = directions[i];
        ivec3 adjacent = currentPos + direction;
        uint adjacentCode = ydVoxelAt(adjacent);



        if (ydCanSupply(adjacentCode)) {
            vec3 candidate = ydFieldAt(field, previousPos + direction) * attenuation;
            best = max(best, candidate);
        }

        ivec3 destination = currentPos + direction * 2;
        uint destinationCode = ydVoxelAt(destination);



        if (ydIsOpen(adjacentCode) && ydCanSupply(destinationCode)) {
            vec3 candidate = ydFieldAt(field, previousPos + direction * 2) * attenuation2;
            best = max(best, candidate);
        }
    }

    return best;
}

void main() {
     ivec3 pos = ivec3(gl_GlobalInvocationID);




 if ((frameCounter & 1) == 1 && all(equal(ivec3(floor(ydCameraPrev)), ivec3(floor(ydCameraPosition))))) {
 imageStore(ydField, pos, texelFetch(ydFieldCopySampler, pos, 0));
 return;
 }
    ivec3 previousPos = pos
        - ivec3(floor(ydCameraPrev))
        + ivec3(floor(ydCameraPosition));

    uint code = ydVoxelAt(pos);
    vec3 light = vec3(0.0);




    float radius = max(COLORED_LIGHT_RADIUS, 1.0);
    float attenuation = exp(-1.0 / radius);

    if (ydIsOpen(code) && frameCounter > 0) {
        vec3 previousLight;
        if ((frameCounter & 1) == 0) {
            previousLight = ydFieldAt(ydFieldSampler, previousPos);
            light = ydPropagate(ydFieldSampler, previousPos, pos, attenuation);
        } else {
            previousLight = ydFieldAt(ydFieldCopySampler, previousPos);
            light = ydPropagate(ydFieldCopySampler, previousPos, pos, attenuation);
        }




        light = mix(previousLight, light, 0.45);
    }



    if (ydIsEmitter(code)) {
        uint emitterTintIndex = (code - YD_VOXEL_EMITTER_BASE) / 15u;
        light = ydEmitterTint(code) * ydEmitterLevel(code) * ydEmitterBoost(emitterTintIndex);
    }



    if (all(equal(pos, ivec3(48, 48, 48))) && ydIsOpen(code)) {
        if (heldItemId == 11001 || heldItemId2 == 11001) {


            light = vec3(1.0, 0.60, 0.26) * (11.0 / 15.0);
        } else if (heldItemId == 11002 || heldItemId2 == 11002) {

            light = vec3(1.0, 0.16, 0.08) * (7.0 / 15.0) * 2.0;
        }
    }




    bool isSolid = code == YD_VOXEL_OPAQUE || ydIsEmitter(code);
    float fieldTag = YD_WORLD_ID + (isSolid ? 16.0 : 0.0);
    vec4 result = vec4(light, fieldTag);

    if ((frameCounter & 1) == 0) {
        imageStore(ydFieldCopy, pos, result);
    } else {
        imageStore(ydField, pos, result);
    }
}
