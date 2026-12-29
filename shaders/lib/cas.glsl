// Runs in Reinhard [0, 1) space so linear HDR highlights are never crushed or NaN.
#define CAS_SOURCE colortex1

vec3 casTap(vec2 uv) {
    vec3 c = max(texture2DLod(CAS_SOURCE, uv, 0.0).rgb, vec3(0.0));
    return c / (1.0 + c);
}

vec3 CAS(vec2 texcoord) {
    vec3 e = casTap(texcoord);

    vec3 left  = casTap(texcoord + vec2(-pixelSizeX, 0.0));
    vec3 right = casTap(texcoord + vec2( pixelSizeX, 0.0));
    vec3 down  = casTap(texcoord + vec2(0.0, -pixelSizeY));
    vec3 up    = casTap(texcoord + vec2(0.0,  pixelSizeY));
    vec3 ul    = casTap(texcoord + vec2(-pixelSizeX,  pixelSizeY));
    vec3 ur    = casTap(texcoord + vec2( pixelSizeX,  pixelSizeY));
    vec3 dl    = casTap(texcoord + vec2(-pixelSizeX, -pixelSizeY));
    vec3 dr    = casTap(texcoord + vec2( pixelSizeX, -pixelSizeY));

    vec3 mnRGB  = min(min(min(left,e),min(right,up)),down);
    vec3 mnRGB2 = min(min(min(mnRGB,ul),min(dl,ur)),dr);
    mnRGB += mnRGB2;

    vec3 mxRGB  = max(max(max(left,e),max(right,up)),down);
    vec3 mxRGB2 = max(max(max(mxRGB,ul),max(dl,ur)),dr);
    mxRGB += mxRGB2;

    vec3 rcpMxRGB = vec3(1.0) / max(mxRGB, vec3(1e-5));
    vec3 ampRGB = clamp(min(mnRGB, 2.0 - mxRGB) * rcpMxRGB, 0.0, 1.0);

    ampRGB = inversesqrt(max(ampRGB, vec3(1e-5)));
    float peak = 8.0 - 3.0 * SHARPENING;
    vec3 wRGB = -vec3(1.0) / (ampRGB * peak);
    vec3 rcpWeightRGB = vec3(1.0) / (1.0 + 4.0 * wRGB);

    vec3 window = (up + down) + (left + right);
    vec3 outColor = clamp((window * wRGB + e) * rcpWeightRGB, 0.0, 0.999);

    return outColor / max(1.0 - outColor, vec3(0.001));
}
