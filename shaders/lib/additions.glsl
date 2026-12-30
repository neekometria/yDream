

#ifdef IRIS_ADDITIONS_UNIFORM_FEET_IN_WATER
#define YD_HAS_FEET_IN_WATER 1
uniform bool feetInWater;
#endif

float ydFeetInWater() {
#ifdef YD_HAS_FEET_IN_WATER
    return feetInWater ? 1.0 : 0.0;
#else
    return 0.0;
#endif
}