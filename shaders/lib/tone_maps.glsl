vec3 ydreamSigmoid(vec3 color) {
    color = 1.4 * color;
    color = color / pow(pow(color, vec3(2.5)) + 1.0, vec3(0.4));

    return pow(color, vec3(1.15));
}

vec3 kneeTone(vec3 color, float knee) {
    float peak = max(max(color.r, color.g), color.b);

    if (peak <= knee) {
        return color;
    }

    float over = (peak - knee) / (1.0 - knee);
    float mapped = knee + (1.0 - knee) * (1.0 - exp(-over));



    return color * (mapped / peak);
}

vec3 naturalTone(vec3 color) {
    color = kneeTone(color, 0.66);
    vec3 curve = color * color * (3.0 - 2.0 * color);
    color = mix(color, curve, 0.10);
    float toneLuma = dot(color, vec3(0.2126, 0.7152, 0.0722));

    return max(mix(vec3(toneLuma), color, 1.08), vec3(0.0));
}






vec3 filmicTone(vec3 color) {
    color = max(color, vec3(0.0));
    float inputLuma = max(luma(color), 0.00001);

    float mapped = kneeTone(vec3(inputLuma), 0.62).x;
    mapped = mix(mapped, mapped * mapped * (3.0 - 2.0 * mapped), 0.28);
    mapped = mapped * 0.994 + 0.006;

    color *= mapped / inputLuma;

    float outLuma = luma(color);
    float midWeight = 1.0 - smoothstep(0.45, 0.90, outLuma);
    color = mix(vec3(outLuma), color, 1.0 + 0.05 * midWeight);

    return max(kneeTone(color, 0.84), vec3(0.0));
}




vec3 ydreamContrast(vec3 color, float gain) {
    float amount = clamp(2.0 * (gain - 1.0), -0.8, 0.8);
    vec3 curved = smoothstep(vec3(0.0), vec3(1.0), color);
    return mix(color, curved, amount);
}

vec3 custom_sigmoid(vec3 color) {
    #if YDREAM_TONEMAP == 1
        return ydreamSigmoid(color);
    #elif YDREAM_TONEMAP == 2
        return naturalTone(color);
    #else
        return filmicTone(color);
    #endif
}
