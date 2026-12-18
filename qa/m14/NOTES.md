# M14 — Integração, Additions e documentação

Validação estática apenas. **Sem rodada em jogo**: o Additions real, o menu do Iris e a aparência
das telas ficam para a QA.

| Item do plano | Status |
|---|---|
| Telas finais, `shaders.properties` limpo | Feito — `SCREEN_END`, `SCREEN_NETHER_ATMOS`, `SCREEN_ACCESSIBILITY`; `SCREEN_END` recebeu todas as opções novas do End e perdeu `END_CORE_SCREEN_CENTER` (opção morta) |
| Lang en/ja/pt-BR completo e coerente | Feito para o escopo v0.7 — 103 chaves novas por idioma, zero duplicatas; lacunas antigas de ja/cloud/underwater permanecem (abaixo) |
| Precedência mood → color style → cor custom | Verificada por leitura/compilação: mood é paleta/tint base; `YDREAM_COLOR_STYLE` escolhe o conjunto de macros de luz/estilo; cores custom continuam por cima do estilo. Mood 0 com strength 1 = paleta antiga. Sem duplicar tint: `END_LIGHT_TINT`/`NETHER_LIGHT_TINT` entram dentro das macros de luz, não no grade global |
| `realtime.properties` estendido | Feito — 58 opções seguras, todas fora de `#if/#elif` direto ou via macro; tipos iguais aos do `config.glsl` |
| DH Textures atrás de `DISTANT_HORIZONS_TEXTURES` | **Cortado** — o Iris ignora `texture.dh_*`/DH Textures do jeito que o plano supunha; não há API estável para o efeito prometido |
| README, créditos, compatibilidade | README atualizado (roadmap v0.7, Nether/End, Additions 58); créditos sem mudança necessária; screenshots **pendentes** |
| Profiles nomeados dos moods | **Não adicionados** (item opcional) |

## Auditoria de opções

- `shaders.properties`: telas cobrem todas as opções numeradas do config exceto as pré-existentes
  de topo (`YDREAM_QUALITY`, `PERFORMANCE_MODE`, `AA_MODE`, `ATAA_QUALITY`, `ACERCADE`) e
  `DH_SHADOW_REACH`/`DH_SHADOW_SOFTNESS` (só em `sliders`, comportamento antigo). Nenhuma opção
  nova ficou órfã.
- `END_CORE_SCREEN_CENTER` existia no config e nas telas mas não era lida por nenhum shader; foi
  removida junto com as entradas de lang.
- `lang`: 760 `option.` em en_US, 761 em pt_BR e 745 em ja_JP; en_US não tem opção sem texto. As
  diferenças são anteriores à v0.7: ja_JP não tem 15 chaves de nuvens/água/DH (`CLOUD_*`,
  `UNDERWATER_*`, `WATER_*`, `DH_*`) e pt_BR tem uma chave extra antiga. As chaves novas do v0.7
  estão nos três idiomas.
- `realtime.properties`: helpers rodaram `#if` direto, `#if` via macro e tipo; 58/58 ok. Ficaram
  fora, por regra: `NETHER_MOOD`, `END_MOOD`, `NETHER_SKY_MODE`, `END_CORE`, `NETHER_CLOSED`,
  `NETHER_BREATH`, `NETHER_SIGILS`, `NETHER_ASH`, `NETHER_SOUL_WISPS`, `END_AURORA`, `END_RIFTS`,
  `END_STAR_SILT`, `END_EYE_*` estruturais e qualquer opção lida por `#if` ou por
  `shaders.properties` (program toggles/buffers).

## Precedência de cor

1. Paleta base (`END_BASE_*`, `NETHER_MOOD_*` em mood 0, `NETHER_EMBER_COLOR_MODE` 1–4).
2. Mood: `mix(base, mood, END_MOOD_STRENGTH)` / `mix(1, mult, NETHER_MOOD_STRENGTH)` no ponto de
   uso. Em `NETHER_EMBER_COLOR_MODE` 1–4 a sobrescrita explícita vence a paleta do mood (só as
   cores de brasa/glow; tint/haze/densidade/calor seguem o mood).
3. `YDREAM_COLOR_STYLE` escolhe as macros de luz ambiente e de céu do Overworld; no End/Nether as
   macros equivalentes usam `END_LIGHT_TINT`/`NETHER_LIGHT_TINT` e não aplicam o grade global.
4. Cores custom (sliders `*_COLOR_R/G/B` etc.) continuam por cima; não há um segundo tint do mood
   no `final_fragment`.

## Additions

- Sem o mod: `realtime.properties` é ignorado pelo Iris; nenhum shader inclui arquivo do mod nem
  depende de uniform dele.
- Com o mod: os 58 sliders aplicam sem reload; mudar qualquer opção fora da lista recarrega como
  sempre.
- DH Textures não foi implementado; o plano (§6.5) só o colocava em M14 depois do rework visual,
  mas não há integração suportada pelo Iris atual para ele — documentado como cortado no README.

## Limites conhecidos

- Screenshots antes/depois não foram gerados.
- Profiles nomeados nos moods não foram adicionados (opcional).
- A chave `DISTANT_HORIZONS_TEXTURES` não existe.
- `shaders.properties` ainda lista opções antigas em `sliders` global; não removi nada existente
  para não quebrar configurações.
- As opções novas de qualidade/tier (ex.: `END_MIST_HEIGHT`, `NETHER_MOOD`) recarregam o pack ao
  mudar; estão na UI, não no realtime.

## Falta a rodada em jogo

- Abrir o pack no menu do Iris em 1.21.1/NeoForge: checar telas, sliders e textos (en/pt/ja).
- Additions ligado: ver a lista de 58 opções no log (`doDebugLogging`) e arrastar sliders.
- Additions desligado: abrir um mundo e confirmar que nada quebrou.
- Capturas de tela e links do README.
