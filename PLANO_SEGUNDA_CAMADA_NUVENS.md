# Plano — Segunda camada de nuvens (Alta e superiores)

## Objetivo

Adicionar uma camada superior opcional de nuvens volumétricas acima da camada atual, como um segundo deck independente (sem conectores entre as camadas). A camada tem **ativação/desativação e configuração manual próprias**, como as nuvens normais (opção + sliders na tela Nuvens), sem alterar o comportamento dos controles da camada inferior.

A opção só entra em ação a partir do perfil **Alta** (`YDREAM_QUALITY >= 3`: Alta, Ultra e Vitrine), no Overworld com nuvens volumétricas, e não cria um segundo passe de nuvens nem novos buffers/texturas/compute.

Fora do escopo desta primeira versão:

- Nether, End, dimensões desconhecidas, planetas/orbitas Northstar e compatibilidade `ATMOSPHERICS_CLOUDS`;
- nuvens vanilla em malha (`CLOUD_TYPE=1`) e nuvem desligada (`CLOUD_TYPE=4`) — ambos já têm `V_CLOUDS == 0`;
- novos buffers, texturas, compute ou chamadas extras de `get_cloud()`;
- novos perfis de qualidade (o valor 4 já existe no seletor; Fancy/Alta e Cinematic/Vitrine ficam com a camada ligada, Potato/Fast com ela desligada).

## Estado atual (pontos que o plano precisa respeitar)

- `shaders/lib/volumetric_clouds.glsl`: `get_cloud()` agora marcha dois decks independentes em até dois trechos (de baixo para cima ou de cima para baixo, conforme a câmera), com a opacidade combinada por `max()`. O ramo antigo (uma faixa, torres que esticam a faixa) continua ativo quando `YDREAM_CLOUD_UPPER` não é definido. A feature de conectores entre as camadas foi removida a pedido: o espaço entre os decks é sempre vazio.
- `shaders/lib/cloud_noise.glsl:43-91`: `cloud_field_with_warp()`, `cloud_field()`, `cloud_column_field_with_warp()` e `cloud_column_field()` compartilham o mesmo warp/vento e a mesma amostra de baixa frequência do `gaux2` (textura `clouds_natural_512_R_8bit.png`). `cloud_column_field()` devolve `vec3(broad, core, upper)`: `.xy` preservam as máscaras antigas das torres de tempestade e `.z` é a cobertura da camada superior.
- `shaders/lib/config.glsl:272-282`: opção e sliders manuais da camada superior; `config.glsl:1132`: macro `YDREAM_CLOUD_UPPER`; `config.glsl:1761-1773`: `CLOUD_BASE_THICKNESS`, `CLOUD_LOWER_TOP_Y`, `CLOUD_UPPER_BASE_Y`, `CLOUD_UPPER_THICKNESS_Y`, `CLOUD_UPPER_TOP_Y` e `CLOUD_VOLUME_TOP`. `config.glsl:1475-1526` e `1597`: passos nominais e efetivos; em Alta o efetivo é 10 (`PERFORMANCE_MODE=2`, `PERF_CLOUDS=100`), Ultra 14 e Vitrine 80. O orçamento novo parte do valor efetivo recebido por `get_cloud()`.
- Consumidores de `get_cloud()`: céu (`common/composite_fragment.glsl:344`), reflexo da água (`common/water_blocks_fragment.glsl:207`), água DH (`common/solid_dh_water_fragment.glsl:237`) e janela de Snell (`lib/water_compose.glsl:91`). Todos herdam a camada superior automaticamente.
- Consumidores de topo/consistência (Fase 2/3): `CLOUD_LOWER_TOP_Y` e `CLOUD_VOLUME_TOP` em `config.glsl:1761-1773`, `lib/cloud_shadow.glsl:20-35`, `dh_water_cloud_coverage()` em `common/solid_dh_water_fragment.glsl:98-150`, AO em `common/deferred_fragment.glsl:181`, terreno visto de cima em `common/solid_blocks_fragment.glsl:722` e `common/solid_dh_blocks_fragment.glsl:258`, e fade de estrelas em `common/prepare_fragment.glsl:393-397`.

## Desenho

### 1. Uma única marcha para o volume inteiro

Não criar `get_cloud_upper()` nem chamar `get_cloud()` duas vezes. O volume é a união de:

1. **camada inferior**: exatamente a geometria atual, sem mudar aparência quando a opção estiver desligada;
2. **lacuna**: ar entre `CLOUD_LOWER_TOP_Y` (topo real da inferior) e a base da superior, sempre vazio;
3. **camada superior**: um deck independente acima, com forma própria.

A densidade é a **união** dos intervalos ocupados (não a soma): em `volumetric_clouds.glsl`, `current_opacity = max(baseOpacity, upperOpacity)`; como os decks não se sobrepõem, o material é contado uma vez.

### 2. Perfil de coluna compartilhado

O helper único de coluna é `cloud_column_field_with_warp()` em `cloud_noise.glsl`, usado por `cloud_column_field()` e pelas chamadas que já têm o warp (marcha visível, luz, câmera). Ele:

- reutiliza a amostra de baixa frequência das torres de tempestade para derivar a cobertura da superior, sem nova textura e sem uma leitura extra por passo;
- mantém o mesmo vento/deslocamento (`cloud_warp`, `CLOUD_HI_FACTOR`, `CLOUD_LOW_FACTOR`) para que as duas camadas viajem juntas;
- é a fonte da máscara da superior para: marcha visível, câmera dentro da nuvem (`camColumn.z`), marcha de luz (`lightColumn.z`), auto-sombra da luz (`farColumn.z`), sombra no chão (`cloud_shadow_amount()`) e `dh_water_cloud_coverage()`. A cobertura exportada em `colortex6` continua derivada de `cloudCoverage` da mesma marcha.

Geometria implementada em `config.glsl:1761-1773`, relativa à camada inferior já escalada por estilo (`CLOUD_SUP_SCALE`/`CLOUD_INF_SCALE`) e ao `CLOUD_HEIGHT_OVERWORLD`:

- `H = CLOUD_BASE_THICKNESS = (CLOUD_PLANE_SUP - CLOUD_PLANE_CENTER) * CLOUD_SUP_SCALE + (CLOUD_PLANE_CENTER - CLOUD_PLANE) * CLOUD_INF_SCALE`;
- `CLOUD_LOWER_TOP_Y = CLOUD_PLANE_CENTER + (CLOUD_PLANE_SUP - CLOUD_PLANE_CENTER) * CLOUD_SUP_SCALE` (topo real da inferior; no estilo arredondado fica abaixo de `CLOUD_PLANE_SUP`);
- `CLOUD_UPPER_BASE_Y = CLOUD_LOWER_TOP_Y + CLOUD_UPPER_GAP * H` (padrão `0.22`);
- `CLOUD_UPPER_THICKNESS_Y = CLOUD_UPPER_THICKNESS * H` (padrão `0.55`);
- `CLOUD_UPPER_TOP_Y = CLOUD_UPPER_BASE_Y + CLOUD_UPPER_THICKNESS_Y`;
- cobertura da superior (`upper`): `smoothstep(upperRare - 0.10, upperRare + 0.12, n)` com `upperRare = (0.42 - rainStrength * 0.12) * CLOUD_UPPER_SPARSITY`; a espessura local é `CLOUD_UPPER_THICKNESS_Y * upper`;
- o ruído de detalhe/erosão existente continua quebrando as bordas do deck superior.

Valores ficam em macros derivadas, não soltos no shader, para o slider de altura mover o conjunto e Alta/Ultra/Vitrine só mudarem orçamento de passos. Ajuste fino dos coeficientes só depois de ver o resultado em jogo.

### 3. Interação com `CLOUD_TOWERS`

Quando a camada superior está ativa, o "empurrão" antigo da torre dentro da faixa única (`volumetric_clouds.glsl`, ramo `#ifndef YDREAM_CLOUD_UPPER`) é desligado, senão haveria duas torres sobrepostas. Não há colunas/conectores entre as camadas; `CLOUD_TOWERS` volta a operar normalmente quando a camada superior está desligada ou em perfil abaixo de Alta.

### 4. Marcha e performance

- **Ordem e término (implementado):** marchar sempre do trecho mais próximo para o mais distante (de baixo para cima ou de cima para baixo, conforme a câmera), acumulando cor/opacidade. Parar assim que a transmissão ficar opaca, como hoje. Quem olha para a inferior quase nunca paga a superior; quem olha para um buraco ou está entre as camadas paga só o necessário.
- **Orçamento (implementado):** a inferior mantém os passos atuais. A superior recebe `upperSamples = samples / 4 < 4 ? 4 : samples / 4` (Alta: +4 sobre 10; Vitrine: +20 sobre 80), sempre depois do `PERF_CLOUDS`/`PERFORMANCE_MODE` já aplicados. O total nunca dobra. O mesmo teto vale para reflexos e janela de água, que já chamam `get_cloud()` com menos passos.
- **Lacuna (implementado):** o trecho superior começa direto em `CLOUD_UPPER_BASE_Y`, pulando a lacuna vazia e concentrando todos os `upperSamples` no deck superior.
- **Sem passe novo:** nada de buffer, textura, compute ou chamada extra em `composite`. A cobertura para oclusão de lens flare continua saindo do mesmo `cloudCoverage`.
- **Iluminação (implementado):** as 4 amostras da marcha de luz (`CLOUD_LIGHT_ENHANCED`) consultam o perfil unido (inferior + superior), para a superior escurecer a inferior. Não aumentar o número de amostras de luz. A auto-sombra clássica (`CLOUD_SELF_SHADOW && !CLOUD_LIGHT_ENHANCED`) também confere a superior à frente do primeiro contato.
- **Sombras no chão (implementado):** `cloud_shadow_amount()` projeta no plano médio da camada superior (`CLOUD_UPPER_BASE_Y + CLOUD_UPPER_THICKNESS_Y * 0.5`) com uma consulta analítica a `cloud_column_field().z`, sem novo loop.

### 5. Consumidores de "topo/volume" (Fase 2)

Definir `CLOUD_VOLUME_TOP` (topo da superior quando ativa, senão `CLOUD_PLANE_SUP`) e usar apenas onde o sentido for "acima de todas as nuvens":

- `maxRayDist`/interseção de planos e fade de distância em `get_cloud()` (a base já usa o trecho mais próximo; revisar o corte em ângulos rasantes com a lacuna);
- detecção de câmera dentro da nuvem e `interiorAmount` (cobre inferior e superior);
- AO desligado dentro da camada (`deferred_fragment.glsl`);
- escurecimento/fog de terreno visto de cima (`solid_blocks_fragment.glsl`, `solid_dh_blocks_fragment.glsl`);
- fade de estrelas perto do horizonte em `prepare_fragment.glsl` — revisar se o limiar deve subir para o novo topo.

Manter `CLOUD_PLANE_CENTER` e `RAIN_CLOUD_OFFSET` ancorados na camada inferior: chuva, névoa e `getAltitudeRain()` não devem mudar de comportamento só porque existe uma camada acima. O `belowLayer`/`horizonFade` atual precisa distinguir câmera abaixo da inferior, entre as camadas e acima da superior; senão a superior some no horizonte ou a inferior some vista de cima.

### 6. Opção, configuração manual e perfis

Bloco de opções em `config.glsl:272-282`, ao lado de `CLOUD_TOWERS`:

- `CLOUD_UPPER_LAYER` (`[0 1]`, padrão `1`): liga/desliga a camada superior. É ignorada abaixo de Alta e nas dimensões/tipos excluídos.
- `CLOUD_UPPER_GAP` (`[0.10 0.15 0.22 0.30 0.40 0.55]`, padrão `0.22`): distância entre `CLOUD_LOWER_TOP_Y` e a base da superior, em fração de `CLOUD_BASE_THICKNESS`.
- `CLOUD_UPPER_THICKNESS` (`[0.25 0.35 0.45 0.55 0.70 0.90]`, padrão `0.55`): espessura máxima da superior, em fração de `CLOUD_BASE_THICKNESS`.
- `CLOUD_UPPER_SPARSITY` (`[0.6 0.7 0.8 0.9 1.0 1.15 1.3 1.45 1.6]`, padrão `1.0`): espaçamento dos bancos da superior (maior = mais lacunas).
- `CLOUD_UPPER_DENSITY` (`[0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4]`, padrão `1.0`): opacidade/concentração da camada superior.
- `CLOUD_UPPER_BRIGHTNESS` (`[0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4]`, padrão `1.0`): multiplicador de cor quando o primeiro contato do raio é a camada superior.

Macro de ativação `YDREAM_CLOUD_UPPER` (`config.glsl:1132`): definida somente com `CLOUD_UPPER_LAYER == 1 && YDREAM_QUALITY >= 3 && V_CLOUDS != 0 && ATMOSPHERICS_CLOUDS == 0 && !UNKNOWN_DIM && !THE_END && !NETHER && !NETHER_CLOSED_ACTIVE && !NO_CLOUDY_SKY && !NORTHSTAR_*`. Todo o código novo fica atrás dela; abaixo de Alta o custo é zero.

- `shaders.properties`:
  - `SCREEN_CLOUDS` inclui `CLOUD_UPPER_LAYER CLOUD_UPPER_GAP CLOUD_UPPER_THICKNESS CLOUD_UPPER_SPARSITY CLOUD_UPPER_DENSITY CLOUD_UPPER_BRIGHTNESS`;
  - `sliders` inclui os cinco sliders `CLOUD_UPPER_GAP`, `CLOUD_UPPER_THICKNESS`, `CLOUD_UPPER_SPARSITY`, `CLOUD_UPPER_DENSITY` e `CLOUD_UPPER_BRIGHTNESS` (o toggle `CLOUD_UPPER_LAYER` não entra em `sliders`);
  - `profile.Fancy` e `profile.Cinematic`: `CLOUD_UPPER_LAYER=1`;
  - `profile.Potato` e `profile.Fast`: `CLOUD_UPPER_LAYER=0`;
  - não criar perfil Ultra novo; o valor 4 já existe no seletor de qualidade.
- `lang/en_US.lang`, `pt_BR.lang`, `ja_JP.lang`: opção, valores do toggle e comentários dos sliders.

## Ordem de implementação

### Fase 1 — Base funcional em Alta (implementada; validação visual pendente)

1. [x] Opção/macro de ativação, perfis, tela, sliders e textos em três idiomas.
2. [x] Helper de coluna compartilhado (`cloud_field_with_warp`, `cloud_column_field_with_warp`, `cloud_column_field`) e constantes derivadas da camada superior.
3. [x] Estender `get_cloud()` para os dois decks independentes (`max()` nas opacidades), mantendo o ramo antigo intacto quando `YDREAM_CLOUD_UPPER` não existe; orçamento de passos da superior. (Conectores entre as camadas foram removidos a pedido.)
4. [x] Câmera dentro/entre/acima e marcha de luz/auto-sombra usando o mesmo perfil; brilho da camada superior no primeiro contato.

**Pronto quando:** em Alta+ com a opção ligada aparecem dois decks separados, sem segundo passe; com a opção desligada ou em Médio/Baixo a cena renderiza pelo caminho antigo; compila sem erros novos. **Status:** compilação estática OK (ver abaixo); falta conferir visualmente em jogo.

### Fase 2 — Consistência (implementada; validação visual pendente)

1. [x] Definido `CLOUD_VOLUME_TOP` em `config.glsl` e atualizado em `deferred_fragment.glsl`, `solid_blocks_fragment.glsl`, `solid_dh_blocks_fragment.glsl` e `prepare_fragment.glsl`.
2. [x] Atualizados `cloud_shadow_amount()` (projeção analítica no plano médio da superior) e `dh_water_cloud_coverage()` (interior e cobertura superior sobre água DH); reflexos de água/DH e janela de Snell já usam `get_cloud()`.
3. [x] Lacuna sempre pulada em `volumetric_clouds.glsl` (o trecho superior começa em `CLOUD_UPPER_BASE_Y`), `upperMaxRayDist` (`6.0x`) e `distanceFade` escalado pela altura do topo (`CLOUD_VOLUME_TOP`).
4. [x] Conferidas dimensões e tipos excluídos no pré-processador e nos wrappers (`world-1`, `world1`, `northstar_mars`, `ATMOSPHERICS_CLOUDS`).

**Pronto quando:** reflexo e céu mostram a mesma nuvem; sombra acompanha as duas camadas; entrar/sair de cada deck não pisca a tela nem liga AO dentro da nuvem; Nether/End/Northstar/Atmospherics e nuvens vanilla não mudam. **Status:** compilação estática OK; falta conferir visualmente em jogo.

### Fase 3 — Performance e acabamento (código/estática concluídos; medição em jogo pendente)

1. [x] Ajustes de acabamento: geometria da superior ancorada em `CLOUD_LOWER_TOP_Y` (corrige o estilo arredondado), `distanceFade` e alcance rasante escalados pelo topo, `horizonFade` distinto entre as camadas (olhar para cima entre elas aplica o fade; olhar para baixo/acima não), e remoção dos conectores entre as camadas (`CLOUD_UPPER_CONNECTORS`, `connOpacity`, `cloudUnion()`).
   - Correção do interior: a detecção de câmera dentro do deck usa o mesmo ruído de detalhe/erosão da marcha e `belowUpper` passa a olhar a base da superior (não o topo), então quem está dentro de uma nuvem não recebe fade nem bleed de horizonte; o horizonte não aparece mais por dentro.
2. [x] Checagem estática completa (`glslangValidator` em harness de 24 variantes e 12 wrappers contra o baseline) sem erros novos.
3. [ ] Medir em jogo com a opção ligada/desligada em cenas fixas: dia limpo, pôr do sol, chuva, câmera abaixo/entre/acima, olhando para o horizonte e para baixo, com água no quadro. Ajustar coeficientes/orçamento de passos se estourar o alvo. **Pendente:** sem Cliente/Iris neste ambiente; não há como medir frame time/p95 aqui.

**Status:** funcionalidade e ajustes de código concluídos; validação visual e de performance reais ficam para a rodada em jogo.

## Validação estática (Fases 1–3)

- `glslangValidator` disponível (`/usr/bin/glslangValidator`, 16.7.0). Harness isolado com `config.glsl + volumetric_clouds.glsl`/`cloud_shadow.glsl` e stubs de `gaux2`, `frameTimeCounter`, `rainStrength`, `sunElevation` e `cameraPosition`; **24 variantes compilaram com exit 0** (20 de nuvens + 4 de sombra): Alta/Ultra/Vitrine ligada, Alta desligada, Médio/Baixo com o valor salvo em 1 (ignorado), alturas 200/6000, `CLOUD_TYPE=5` (arredondada), `CLOUD_TYPE=1/4`, `CLOUD_TOWERS=0`, `CLOUD_LIGHTING=1/2`, extremos dos sliders manuais, Nether, End, Northstar Marte e `ATMOSPHERICS_CLOUDS=1`.
- Checagem do pré-processador: o código novo (`upperSamples`) aparece só em Alta/Ultra/Vitrine/arredondada; fica fora em Alta desligada, Médio/Baixo, vanilla, nuvem desligada, Nether, End, Northstar Marte e Atmospherics.
- Wrappers completos (expansão de `#include`, stubs de ambiente e stubs DH para `dh_*`): 12/12 wrappers têm o mesmo resultado do baseline — `world0/composite.fsh`, `world0/gbuffers_water.fsh`, `world0/deferred.fsh`, `world0/gbuffers_terrain.vsh`, `world0/gbuffers_terrain.fsh`, `world0/prepare.fsh` (falha pré-existente de ambiente nos dois lados), `world0/dh_terrain.fsh`, `world0/dh_water.fsh`, `world-1/composite.fsh`, `world-1/gbuffers_terrain.vsh`, `world1/composite.fsh` e `northstar_mars/composite.fsh`.
- Conferência de opções: os 6 `CLOUD_UPPER_*` (sem `CLOUD_UPPER_CONNECTORS`) estão em `config.glsl`, `SCREEN_CLOUDS` e nos três `.lang`; os 5 sliders estão em `sliders`; os perfis Potato/Fast=0 e Fancy/Cinematic=1 estão presentes.
- Limites do harness: para o `glslangValidator` estrito em GLSL 1.20, o harness normalizou definições `x.0` usadas em `#if` e o macro `PERF_STEPS` (questões pré-existentes do pack); o código real não foi alterado para isso. Sem rodada em jogo.

## Critérios de aceite

- **Funcional:** Alta/Ultra/Vitrine + opção ligada = camada superior visível como deck independente, sem conectores entre as camadas e sem alterar a camada inferior. Opção desligada = visual atual preservado.
- **Configuração manual:** `CLOUD_UPPER_LAYER`, `CLOUD_UPPER_GAP`, `CLOUD_UPPER_THICKNESS`, `CLOUD_UPPER_SPARSITY`, `CLOUD_UPPER_DENSITY` e `CLOUD_UPPER_BRIGHTNESS` alteram apenas a camada superior; os controles da camada inferior permanecem independentes e com o comportamento atual.
- **Gating:** Bem Baixo/Baixo/Médio não executam o código novo e não mostram a camada superior mesmo com o valor salvo em 1. Tipos/dimensões excluídos também não mudam.
- **Consistência:** céu, reflexo da água, janela de Snell, sombra no chão, lens flare e detecção de câmera dentro da nuvem concordam entre si. Sem nuvem "fantasma" só no reflexo ou só na sombra.
- **Performance:** nenhum buffer/passe/textura novo. Em Alta, custo p95 do passe de nuvens com a opção ligada ≤ +50% no pior caso (raio cruzando os dois decks) e tipicamente ≤ +25% em cenas comuns, graças ao término antecipado e à lacuna pulada; frame p95 total sem regressão perceptível frente ao orçamento atual do perfil. Se estourar, cortar primeiro o orçamento da superior, não o visual da inferior. Em Vitrine, o teto de passos pode ser maior, mas ainda sem dobrar.
- **Compatibilidade:** nenhuma mudança visual em perfis abaixo de Alta, com a opção desligada, ou em dimensões/estilos fora do escopo.

## Riscos e pontos de atenção

- **Custo real em Alta:** só há 10 passos efetivos hoje; a camada superior recebe 4 extras e a lacuna vazia é pulada. Validar primeiro em Alta, não só em Vitrine, e cortar o orçamento da superior se ficar serrilhada ou custar demais.
- **Inlining/registradores:** ampliar `get_cloud()` aumenta o shader compilado. Manter um helper compartilhado e evitar duplicar a função inteira; conferir compilação no Iris, não só no validador GLSL.
- **Fade no horizonte:** o fade e o alcance rasante agora escalam com `CLOUD_VOLUME_TOP`, e o fade de horizonte distingue câmera entre as camadas; ainda assim, testar com altura 200 e 6000 e no estilo arredondado para confirmar que a superior não corta antes da inferior.
- **Sombras:** incluir a superior no `cloud_shadow_amount()` pode pesar em terreno/vegetação; medir antes de manter a versão completa, e usar a aproximação analítica se necessário.
- **Sem validação em jogo neste ambiente:** compilação estática e revisão de código não substituem a matriz visual/performance acima em Minecraft com Iris. O recurso só deve ser considerado pronto depois dessa rodada.
