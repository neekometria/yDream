






















layout (r32ui) coherent uniform uimage3D ydVoxel;


in vec4 at_midBlock;


const uint YD_VOXEL_OPAQUE = 2u;
const uint YD_VOXEL_EMITTER_BASE = 32u;




float ydreamFamilyLevel(uint tintIndex) {
    if (tintIndex == 0u) { return 14.0; }
    if (tintIndex == 1u) { return 13.0; }
    if (tintIndex == 2u) { return 11.0; }
    return 15.0;
}

float ydreamSourceLevel(float familyLevel, float fallbackLevel) {
    float sourceLevel = min(familyLevel, fallbackLevel);
    #ifdef IRIS_FEATURE_BLOCK_EMISSION_ATTRIBUTE
        float irisLevel = floor(at_midBlock.w + 0.5);
        if (irisLevel >= 1.0) {
            sourceLevel = min(sourceLevel, irisLevel);
        }
    #endif
    return clamp(sourceLevel, 1.0, 15.0);
}

uint ydreamEmitterCodeAt(uint tintIndex, float fallbackLevel) {
    uint sourceLevel = uint(floor(ydreamSourceLevel(ydreamFamilyLevel(tintIndex), fallbackLevel) + 0.5));
    return YD_VOXEL_EMITTER_BASE + tintIndex * 15u + sourceLevel - 1u;
}

uint ydreamEmitterCode(uint tintIndex) {
    return ydreamEmitterCodeAt(tintIndex, 15.0);
}

void ydreamVoxelize(vec4 vertexPosition, vec4 midBlock, uint code) {



    vec3 modelCenter = vertexPosition.xyz + midBlock.xyz / 64.0;
    vec3 viewCenter = mat3(gl_ModelViewMatrix) * modelCenter + gl_ModelViewMatrix[3].xyz;
    vec3 worldCenter = mat3(shadowModelViewInverse) * viewCenter + shadowModelViewInverse[3].xyz;


    vec3 cellPosition = worldCenter + fract(cameraPosition) + vec3(48.0, 48.0, 48.0);
    ivec3 voxel = ivec3(floor(cellPosition));

    if (any(lessThan(voxel, ivec3(0))) ||
        any(greaterThanEqual(voxel, ivec3(96, 96, 96)))) {
        return;
    }




    imageAtomicMax(ydVoxel, voxel, code);
}
