// Fundacao da atmosfera mitica (M5): um contrato, duas dimensoes.
// Toda cor de ceu/nevoa sai de ydSkyBase()/ydSkyFogColor() por dimensao,
// e o terreno vanilla, o LOD do DH e o Voxy chamam a mesma funcao. O que
// muda por mood entra nessas funcoes: 0 preserva o visual da v0.6.
// Fases lentas e noise compartilhado (fbm3/hash12) entram junto com as
// camadas que os usam; antes disso seriam codigo morto.
#ifndef YD_MYTHIC_COMMON
#define YD_MYTHIC_COMMON

#if defined NETHER
 #define YD_MOOD NETHER_MOOD
#elif defined THE_END
 #define YD_MOOD END_MOOD
#else
 #define YD_MOOD 0
#endif

#endif