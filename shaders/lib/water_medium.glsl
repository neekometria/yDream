





#ifndef YDREAM_WATER_MEDIUM_INCLUDED
#define YDREAM_WATER_MEDIUM_INCLUDED




vec3 ydr_water_absorption_coeff() {
    return vec3(5.60, 1.45, 1.00) * max(WATER_ABSORPTION, 0.001);
}


vec3 ydr_water_absorption() {
    return ydr_water_absorption_coeff();
}


vec3 ydr_water_column_extinction() {
    return vec3(0.070, 0.038, 0.022) *
        ((UNDERWATER_FOG_DENSITY * 0.5 + WATER_ABSORPTION * 4.0) * 0.55);
}


float ydr_water_column_extinction_scalar() {
    return (0.035 + 0.014 * UNDERWATER_FOG_DENSITY) * max(UNDERWATER_DARKNESS, 0.5);
}



vec3 ydr_water_transmittance(vec3 sigma, float distanceBlocks) {
    return exp(-sigma * max(distanceBlocks, 0.0));
}

vec3 ydr_water_body_transmittance(float thicknessBlocks) {
    return ydr_water_transmittance(ydr_water_absorption_coeff(), thicknessBlocks);
}

vec3 ydr_water_column_transmittance(float distanceBlocks) {
    return ydr_water_transmittance(ydr_water_column_extinction(), distanceBlocks);
}



float ydr_water_submerged_path(float rayDistance, vec3 rayDirection,
    float cameraPosY, float surfaceY) {
    float path = max(rayDistance, 0.0);
    if (rayDirection.y > 0.0001 && cameraPosY < surfaceY) {
        float surfaceDistance = (surfaceY - cameraPosY) / rayDirection.y;
        path = min(path, max(surfaceDistance, 0.0));
    }
    return path;
}


float ydr_water_view_to_ray_distance(float viewDepth, vec3 viewRay) {
    return max(viewDepth, 0.0) / max(-normalize(viewRay).z, 0.0001);
}

vec3 ydr_water_effective_transmittance(float distanceBlocks) {
    float d = max(distanceBlocks, 0.0);
    vec3 transmittance = ydr_water_column_transmittance(d);
    transmittance = mix(vec3(1.0), transmittance, smoothstep(1.0, 6.0, d));




    return transmittance * (1.0 - smoothstep(28.0, 64.0, d));
}

float ydr_water_column_fog_amount(float distanceBlocks) {
    return 1.0 - exp(-max(distanceBlocks, 0.0) * ydr_water_column_extinction_scalar());
}


float ydr_water_vertical_depth(float cameraPosY) {
    return max(62.0 - cameraPosY, 0.0);
}

float ydr_water_depth_darkening(float verticalDepth) {
    return exp(-verticalDepth * 0.025 * UNDERWATER_DARKNESS);
}

float ydr_water_column_darkening(float waterPath) {
    return exp(-waterPath * 0.035 * UNDERWATER_DARKNESS);
}







vec3 ydr_water_column_fog_radiance(vec3 lightColor, float skyBrightness,
    float cameraPosY) {
    return ydr_water_underwater_fog_radiance(lightColor, skyBrightness, cameraPosY) *
        ydr_water_depth_darkening(ydr_water_vertical_depth(cameraPosY));
}

vec3 ydr_water_apply_column_fog(vec3 sceneColor, vec3 lightColor,
    float skyBrightness, float cameraPosY, float distanceBlocks) {
    vec3 transmittance = ydr_water_effective_transmittance(distanceBlocks);
    vec3 fogRadiance = ydr_water_column_fog_radiance(
        lightColor, skyBrightness, cameraPosY
    );
    return sceneColor * transmittance + fogRadiance * (vec3(1.0) - transmittance);
}



float ydr_water_surface_distance(vec3 fragposView) {
    return max(-fragposView.z, 0.05);
}





const float YDR_WATER_SURFACE_HIDE_DEPTH = 5.0;




const float YDR_WATER_SHALLOW_VEIL = 0.22;

float ydr_water_surface_thickness(float bedViewDist, float surfaceViewDist) {
    const float noBed = 1e8;
    if (bedViewDist >= noBed) return YDR_WATER_SURFACE_HIDE_DEPTH;
    return clamp(bedViewDist - surfaceViewDist, 0.0, YDR_WATER_SURFACE_HIDE_DEPTH);
}

#endif
