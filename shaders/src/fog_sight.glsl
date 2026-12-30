


#if defined NETHER && NETHER_FOG_DISTANCE == 1
    float sight = NETHER_SIGHT;
#elif defined DISTANT_HORIZONS
    float sight = dhRenderDistance;
#elif defined VOXY
    float sight = vxRenderDistance * 16.0;
#else
    float sight = far;
#endif
