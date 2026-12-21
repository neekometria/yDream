# End — roteiro de validação em jogo (12 cenários)

Executar em cliente real (Minecraft 1.21.x + Iris) com a yDream. Anotar por cenário:
perfil de qualidade, render distance, FPS médio/p95 (F3), artefatos e captura antes/depois.

## Preparação

- Criar uma cópia do mundo de QA ou usar mundo de teste; manter o pack em `shaderpacks/yDream`.
- Anotar versão do Iris, driver, GPU e resolução da janela.
- Perfis mínimos: `YDREAM_QUALITY=0` (Potato), `2` (Fancy) e `3` (High); repetir o céu e a
  ilha principal em `5` (Showcase).
- Render distances: 6, 12 e 24 chunks (com e sem DH/Voxy quando instalados).
- Fixar o tempo/FOV para comparar: FOV 70, `time set 6000` é irrelevante no End; usar
  `weather clear` e desligar nuvens/partículas de clima fora do End quando aplicável.
- Guardar capturas em `qa/m11/evidence/` com nome `cenario_perfil_rd.png`.

## Comandos úteis (mundo de teste, cheats ativados)

```
/gamemode creative
/effect give @s minecraft:night_vision infinite 255 true
/gamerule doMobSpawning false
/gamerule doDaylightCycle false
/weather clear
/tp @s 0 80 0 0 15          # ilha principal, olhando para o horizonte
/locate structure minecraft:end_city
/locate biome minecraft:end_highlands
/locate biome minecraft:end_midlands
/locate biome minecraft:end_barrens
/locate biome minecraft:small_end_islands
/setblock ~ ~ ~ minecraft:end_gateway   # gateway de teste; remover depois com /setblock ~ ~ ~ air
/summon minecraft:end_crystal ~ ~5 ~5   # cristal isolado para raio/partículas
/summon minecraft:ender_dragon ~ ~15 ~   # combate; usar só em cópia descartável
```

Para olhar para baixo use `/tp @s 0 80 0 0 85` (pitch positivo para baixo) e para cima
`/tp @s 0 80 0 0 -85`. Para as ilhas externas pegue as coordenadas de `/locate` ou use um
gateway.

## Matriz mínima

| # | Cenário | Perfil | RD | O que verificar | Status |
|---|---|---|---|---|---|
| 1 | Chegada pelo portal do End | 2 e 3 | 12 | Transição Overworld→End, sem flash/faixa; portal e partículas preservados | Pendente |
| 2 | Panorâmica da ilha principal | 0, 2, 3, 5 | 6/12/24 | Pilares, obsidiana, nebulosa/estrelas no céu, horizonte contínuo | Pendente |
| 3 | Olhar direto ao céu | 0, 2, 3 | 12 | Nebulosa/estrelas/véus; sem aliasing, faixas ou estrela piscando rápido | Pendente |
| 4 | Olhar direto ao vazio | 2 e 3 | 12 | Gradiente até o vazio, sem faixas, cortes ou superfície falsa | Pendente |
| 5 | Ilhas distantes | 2 e 3 | 12/24 | Atenuação/fog progressivos; sem costura DH/Voxy ou contorno duro | Pendente |
| 6 | End Highlands | 3 | 12 | Neve/terreno preservados; contraste e leitura das formas | Pendente |
| 7 | End Midlands + Barrens | 3 | 12 | End stone sem filtro roxo; densidade de fog coerente | Pendente |
| 8 | Small End Islands | 2 e 3 | 6/12 | Isolamento, vazio ao redor, horizonte limpo | Pendente |
| 9 | End Cities longe e perto | 3 | 12/24 | Purpur visível na distância; não some no fog; sheen sutil | Pendente |
| 10 | Pilares + End Crystals | 3 | 12 | Obsidiana contrasta; cristal/raio legíveis, sem blowout | Pendente |
| 11 | Combate com Ender Dragon | 2 e 3 | 12 | Dragão, breath, partículas, raios e explosões preservados; sem flicker do céu | Pendente |
| 12 | Ilhas externas + End Gateway | 2 e 3 | 12/24 | Gateway/portal com poeira sutil; ilhas externas e horizonte estáveis | Pendente |

## Checagens de acessibilidade e opções

- `ACCESS_REDUCE_MOTION=1`: cintilação, eco e poeira devem ficar estáticos.
- Moods 0/1/2 e `END_MOOD_STRENGTH=0`: trocar sem recarregar o pack (opções em tempo real) e
  conferir que o fog acompanha a paleta.
- `END_NEBULA=0`, `END_STARS=0`, `END_RIFTS=1`, `END_STAR_SILT=1`: confirmar que
  cada camada liga/desliga isoladamente e que o custo do céu cai ao desligar.
- `END_ECHO=1`: conferir que o eco é lento e some com Reduce motion.

## Métricas

Registrar FPS mínimo/médio e p95 (ou frame time em ms) nos perfis 0, 2, 3 e 5 na ilha principal
e olhando para o céu; comparar com o Overworld no mesmo perfil. Se o High estourar o orçamento,
cortar primeiro as camadas opcionais (`END_STARS`, `END_NEBULA` em qualidade 2) ou o `farHaze`
da nebulosa em `YDREAM_QUALITY >= 4`.

## Evidência já disponível

- `qa/m11/evidence/end_sky_preview.png`: prévia off-line do céu (mood 0, qualidade 3, 4 câmeras).
- Compilação estática de `world1/*`: registrada em `qa/m11/NOTES.md`.
- **Ainda não há capturas em jogo nem medição de FPS/p95**: esta é a pendência bloqueante.
