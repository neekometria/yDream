#include "/lib/config.glsl"




uniform usampler3D ydEmitSampler;

uniform sampler2D colortex8;
uniform sampler2D colortex11;
uniform float frameTime;


uniform int heldItemId;
uniform int heldItemId2;




const bool colortex8Clear = false;

varying vec2 texcoord;

float vuMax3(vec3 v) {
    return max(v.r, max(v.g, v.b));
}


vec4 vuHistory(vec3 idx) {
    if (idx.x < 0.0 || idx.y < 0.0 || idx.z < 0.0 || idx.x >= 96.0 || idx.y >= 96.0 || idx.z >= 96.0) {
        return vec4(0.0);
    }
    float tileX = mod(idx.y, 7.0);
    float tileY = floor(idx.y / 7.0);
    vec2 texel = vec2(tileX * 96.0 + idx.x, tileY * 96.0 + idx.z) + 0.5;
    vec4 raw = texture2DLod(colortex8, texel / 672.0, 0.0);




    if (raw.a > 0.25 && raw.a < 0.75) {
        return vec4(0.0);
    }

    return raw;
}


vec4 vuEmit(vec3 idx) {
    if (idx.x < 0.0 || idx.y < 0.0 || idx.z < 0.0 || idx.x >= 96.0 || idx.y >= 96.0 || idx.z >= 96.0) {
        return vec4(0.0);
    }
    return unpackUnorm4x8(texelFetch(ydEmitSampler, ivec3(idx), 0).r);
}

void vuAccumulate(vec3 candidate, float loss, inout vec3 bestHue, inout float bestStrength) {
    float strength = vuMax3(candidate);

    if (strength > loss) {
        strength -= loss;





        if (strength > bestStrength) {
            bestStrength = strength;
            bestHue = candidate / vuMax3(candidate);
        }
    }
}

void main() {
    vec2 pixel = floor(gl_FragCoord.xy);
    float tileX = floor(pixel.x / 96.0);
    float tileY = floor(pixel.y / 96.0);
    float slice = tileY * 7.0 + tileX;
    vec3 idx = vec3(mod(pixel.x, 96.0), slice, mod(pixel.y, 96.0));

    vec3 best = vec3(0.0);
    vec3 bestHue = vec3(0.0);
    float bestStrength = 0.0;






    vec3 ydDelta = floor(texture2DLod(colortex11, texcoord, 0.0).rgb * 8.0 + 0.5) - 4.0;
    vec3 prevIdx = idx + ydDelta;





    vec4 emitData = vuEmit(idx);
    float emitAlpha = emitData.a;
    float solidity = emitAlpha > 0.05 ? 1.0 : 0.0;

    if (slice < 96.0 && tileX < 7.0 && tileY < 7.0) {
        float stepLoss = 1.0 / COLORED_LIGHT_RADIUS;




        float seedStrength = 0.0;
        vec3 seedHue = vec3(0.0);

        if (emitAlpha > 0.9) {
            vec3 tint = vec3(emitData.r, emitData.g, emitData.b);
            float peak = vuMax3(tint);

            if (peak > 0.02) {
                seedStrength = 1.0;
                seedHue = tint / peak;


            }
        }

        if (solidity < 0.5) {





            float ft = frameTime > 1.0 ? frameTime * 0.001 : frameTime;
            float vuDecay = clamp(ft * 1.2, 0.01, 0.25);
            vuAccumulate(vuHistory(prevIdx).rgb, vuDecay, bestHue, bestStrength);

            for (int dx = -1; dx <= 1; dx++) {
                for (int dy = -1; dy <= 1; dy++) {
                    for (int dz = -1; dz <= 1; dz++) {
                        if (dx != 0 || dy != 0 || dz != 0) {
                            vec3 offset = vec3(float(dx), float(dy), float(dz));
                            vuAccumulate(vuHistory(prevIdx + offset).rgb, stepLoss * length(offset), bestHue, bestStrength);
                        }
                    }
                }
            }

            if (seedStrength > 0.0) {
                vuAccumulate(seedHue * seedStrength, 0.0, bestHue, bestStrength);
            }






            if (idx.x == 48.0 && idx.y == 48.0 && idx.z == 48.0) {
                if (heldItemId == 11001 || heldItemId2 == 11001) {
                    vuAccumulate(vec3(1.0, 0.60, 0.26), 0.0, bestHue, bestStrength);
                } else if (heldItemId == 11002 || heldItemId2 == 11002) {
                    vuAccumulate(vec3(1.0, 0.16, 0.08), 0.0, bestHue, bestStrength);
                }
            }

            if (bestStrength > 0.0) {
                best = bestHue * bestStrength;
            }



            best = clamp(best, vec3(0.0), vec3(1.0));
        } else {



            best = vuHistory(prevIdx).rgb;

            if (seedStrength > 0.0) {
                best = seedHue * seedStrength;
            }
        }
    }

    /* DRAWBUFFERS:8 */
    gl_FragData[0] = vec4(best, solidity);
}
