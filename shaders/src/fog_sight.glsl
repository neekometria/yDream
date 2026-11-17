// Alcance da nevoa no Nether/End. Os chunks vanilla e o LOD (DH/Voxy) tem de
// usar exatamente o mesmo valor: se o vanilla satura a nevoa antes, a emenda
// aparece na borda do DH. Incluido dentro de main(), entao declara `sight`.
#if defined NETHER && NETHER_FOG_DISTANCE == 1
    float sight = NETHER_SIGHT;
#elif defined DISTANT_HORIZONS
    float sight = dhRenderDistance;
#elif defined VOXY
    float sight = vxRenderDistance * 16.0;
#else
    float sight = far;
#endif
