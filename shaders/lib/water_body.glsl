





#ifndef YDREAM_WATER_BODY_INCLUDED
#define YDREAM_WATER_BODY_INCLUDED

#include "/lib/water_color.glsl"
#include "/lib/water_medium.glsl"





float ydr_water_linear_depth_standard(float depthSample) {
    return gbufferProjection[3][2] /
        (gbufferProjection[2][2] + 2.0 * depthSample - 1.0);
}

#ifdef DISTANT_HORIZONS

float ydr_water_linear_depth_dh(float depthSample) {
    return 2.0 * dhNearPlane * dhFarPlane /
        (dhFarPlane + dhNearPlane - (2.0 * depthSample - 1.0) *
        (dhFarPlane - dhNearPlane));
}
#endif



vec3 water_body(vec3 surfaceColor, vec3 refractedColor, float waterThickness) {
    float thickness = max(waterThickness, 0.0);

    vec3 transmit = ydr_water_body_transmittance(thickness);

    vec3 shallowScatter = mix(WATER_COLOR, surfaceColor * vec3(0.86, 1.02, 1.24), 0.45);
    float depthMix = clamp((1.0 - exp(-thickness * 0.45)) *
        clamp(YDREAM_WATER_DEPTH_TINT, 0.0, 1.5), 0.0, 1.0);
    vec3 scatter = mix(shallowScatter, WATER_COLOR * 0.68, depthMix);

    return refractedColor * transmit + scatter * (1.0 - transmit) * 1.15;
}







vec3 ydr_bed_underwater_fog(vec3 bedColor, float surfaceDepth, vec2 refractUV,
    float destinationDepth, float destDHDepth, float visibleSky, vec3 lightColor) {
    float bedDist = 1e8;
    #ifdef DISTANT_HORIZONS
        if (destDHDepth > 0.000001 && destDHDepth < 0.999999) {
            bedDist = ydr_water_linear_depth_dh(destDHDepth);
        }
    #endif
    if (destinationDepth < 0.999999) {
        float viewDepth = ydr_water_linear_depth_standard(destinationDepth);
        bedDist = min(bedDist, viewDepth);
    }







    if (bedDist >= 1e8 || bedDist <= surfaceDepth) {
        return ydr_water_column_fog_radiance(lightColor, visibleSky, cameraPosition.y);
    }

    vec2 ndc = refractUV * 2.0 - 1.0;
    vec3 viewRay = normalize((gbufferProjectionInverse * vec4(ndc, 1.0, 1.0)).xyz);
    float bedRayDistance = ydr_water_view_to_ray_distance(bedDist, viewRay);
    float surfaceRayDistance = ydr_water_view_to_ray_distance(surfaceDepth, viewRay);
    float waterPath = max(bedRayDistance - surfaceRayDistance, 0.0);

    vec3 waterPathFog = ydr_water_apply_column_fog(
        bedColor, lightColor, visibleSky, cameraPosition.y, waterPath
    );





    return mix(
        waterPathFog,
        ydr_water_column_fog_radiance(lightColor, visibleSky, cameraPosition.y),
        max(smoothstep(YDR_WATER_SURFACE_HIDE_DEPTH - 2.0,
            YDR_WATER_SURFACE_HIDE_DEPTH, waterPath), YDR_WATER_SHALLOW_VEIL)
    );
}

#endif
