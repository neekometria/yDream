#if MC_VERSION >= 11300
    umbral = cloud_daily_umbral();
#else
    umbral = cloud_daily_umbral();
#endif

#include "/src/cloud_palette.glsl"
