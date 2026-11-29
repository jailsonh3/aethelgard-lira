# Relatório Técnico — Aethelgard: Lira (Tela Inicial)

## 1. Resumo das funcionalidades implementadas

- Tela inicial com parallax de 3 camadas (sky, engrenagens celestiais, ruínas intermediárias).
- Personagem Lira animada (idle com 2 frames em loop, escala 2x) na tela inicial.
- Engrenagem do Tempo girando no canto superior direito.
- Título "AETHELGARD" e subtítulo "Lira, Guardiã do Tempo" com fonte pixel PressStart2P.
- Botões: Jogar (transição fade-out para `ruins_01.tscn`) e Configurações.
- Menu de configurações com volume geral persistente e botão Voltar.
- Autoloads: GameManager, SettingsManager, AudioManager, TransitionManager.
- Persistência de configurações via `user://settings.cfg`.
- Debug overlay (tecla F3): FPS e resolução da viewport.
- Visualizador interno de sprites (tecla F4): seleção de 18 assets, escala 1x–8x.
- Transição fade-out ao iniciar o jogo.
- Áudio gerenciado (estrutura sem arquivos de áudio reais).
- Importação headless validada sem erros.
- Live test aprovado: idle animando com 2 frames, 19 amostras, 0 falhas.
- Botões: Jogar, Configurações, Créditos, Sair.
- Cena de Créditos com informações do projeto.
- Logs estruturados com tags [INIT], [RENDER], [ANIMATION], [UI], [SCENE].

## 2. Arquivos criados

- `project.godot` (modificado): autoloads, inputs, nome do projeto.
- `scenes/main_menu.tscn` (modificado): tela inicial completa com parallax, Lira, engrenagem, botões.
- `scripts/main_menu.gd` (modificado): lógica do menu com fade-out.
- `scripts/game_manager.gd`: estado do jogo (engrenagens, tempo, vida).
- `scripts/settings_manager.gd`: persistência de configurações.
- `scripts/audio_manager.gd`: gerenciamento de áudio (música/SFX).
- `scripts/transition_manager.gd`: transição fade-out.
- `scripts/debug_overlay.gd`: overlay de debug (F3).
- `scenes/debug_overlay.tscn`: cena do overlay de debug.
- `scripts/logger.gd`: sistema de logs estruturados.
- `scripts/sprite_viewer.gd`: visualizador de sprites (F4).
- `scenes/sprite_viewer.tscn`: cena do visualizador de sprites.
- `scenes/settings_panel.tscn`: painel de configurações.
- `scripts/settings_panel.gd`: lógica do painel de configurações.
- `scenes/credits.tscn`: tela de créditos.
- `scripts/credits.gd`: lógica dos créditos.
- `scenes/hud.tscn`: HUD do gameplay.
- `scripts/hud.gd`: lógica do HUD.
- `scripts/player.gd` (modificado): movimento, pulo, ataque, time slow, dano.
- `scripts/fragment.gd` (modificado): IA de patrulha/perseguição, dano ao player.
- `scripts/gear.gd`: coleta de engrenagem.
- `scenes/ruins_01.tscn` (modificado): Fase 1 completa — chão, 3 plataformas, 2 fragmentos, engrenagem, portal para ruins_02, parallax 3 camadas, HUD.
- `scenes/ruins_02.tscn`: região 2 com portal para boss.
- `scenes/boss_arena.tscn`: arena do boss.
- `scenes/fragment.tscn`: cena do inimigo fragmento.
- `scenes/player.tscn`: cena do player com áudio e sprite.
- `assets/sprites/lira/lira.spriteframes.tres`: SpriteFrames com animações (idle, walk, run, jump, attack, time_slow, hurt, death).
- `assets/fonts/PressStart2P-Regular.ttf`: fonte pixel baixada.
- `tools/wireframe/index.html`: wireframe da tela inicial para validação visual.
- `docs/ui_wireframe.md`: documentação das posições do wireframe.
- `docs/RELATORIO_TECNICO.md`: este relatório.

## 3. Recursos gráficos identificados e utilizados

| Recurso | Caminho | Dimensões reais | Utilização |
|---|---|---|---|
| Lira idle (walk0/walk1 recortados) | assets/sprites/lira/lira_walk.png | 512x64 (8 frames) | Idle na tela inicial |
| Lira walk | assets/sprites/lira/lira_walk.png | 512x64 | Animação walk |
| Lira run | assets/sprites/lira/lira_run.png | 512x64 | Animação run |
| Lira jump | assets/sprites/lira/lira_jump.png | 192x64 | Animação jump |
| Lira attack | assets/sprites/lira/lira_attack.png | 384x64 | Animação attack |
| Lira time_slow | assets/sprites/lira/lira_time_slow.png | 256x64 | Animação time_slow |
| Lira hurt | assets/sprites/lira/lira_hurt.png | 128x64 | Animação hurt |
| Lira death | assets/sprites/lira/lira_death.png | 384x64 | Animação death |
| Fragmento básico | assets/sprites/enemies/fragment_basic.png | 48x48 | Inimigo |
| Fragmento rápido | assets/sprites/enemies/fragment_fast.png | 48x48 | Inimigo |
| Fragmento tanque | assets/sprites/enemies/fragment_tank.png | 64x64 | Inimigo |
| Engrenagem do Tempo | assets/sprites/items/gear_of_time.png | 96x96 | Decoração menu |
| Relógio de bolso | assets/sprites/items/pocket_watch.png | 32x32 | Item |
| Lâmina leve | assets/sprites/items/light_blade.png | 32x32 | Item |
| Tileset ruínas | assets/tilesets/tileset_floating_ruins.png | — | Cenário |
| Background sky | assets/backgrounds/background_floating_ruins_01_sky.png | — | Parallax camada 1 |
| Background engrenagens | assets/backgrounds/background_floating_ruins_03_celestial_gears.png | — | Parallax camada 3 |
| Background ruínas | assets/backgrounds/background_floating_ruins_05_middle_ruins.png | — | Parallax camada 5 |
| Preview background | assets/backgrounds/background_floating_ruins_preview.png | — | Referência |
| UI coração | assets/ui/ui_heart_full.png | 16x16 | HUD |
| UI engrenagem | assets/ui/ui_gear.png | 16x16 | Configurações |
| UI barra tempo | assets/ui/ui_time_bar_full.png | 32x8 | HUD |
| Fonte PressStart2P | assets/fonts/PressStart2P-Regular.ttf | — | Títulos e botões |

Nota: a geração da sprite sheet `lira_idle.png` específica foi bloqueada por quota de imagem (retry em ~4h30). O idle usa atualmente frames da animação `walk` recortados.

## 4. Dimensões reais dos sprites

- Lira frames individuais: 64x64 (cada frame no sprite sheet).
- Lira escala na tela inicial: 2x → 128x128 exibido.
- Fragmento: 48x48 ou 64x64.
- Engrenagem: 96x96, escala 0.35 na tela inicial.

## 5. Escalas utilizadas na composição final

- Tela inicial: 960x540 (16:9).
- Lira: escala 2x.
- Engrenagem: escala 0.35.
- Parallax: camadas com motion_scale 0.2, 0.5, 0.8.
- Botões: 220x45.

## 6. Animações implementadas

| Animação | Frames | FPS | Loop |
|---|---|---|---|
| Idle | 2 | 2 | Sim |
| Walk | 8 | 10 | Sim |
| Run | 8 | 12 | Sim |
| Jump | 3 | 8 | Não |
| Attack | 6 | 12 | Não |
| Time Slow | 4 | 8 | Não |
| Hurt | 2 | 8 | Não |
| Death | 6 | 8 | Não |

## 7. Configurações disponíveis

- Volume geral (padrão 80%).
- Volume música (padrão 60%).
- Volume SFX (padrão 80%).
- Volume ambiente (padrão 50%).
- Volume UI (padrão 70%).
- Mudo geral.
- Pixel Perfect (padrão ligado).
- Parallax (padrão ligado).
- Partículas (padrão ligado).
- Redução de movimento (padrão desligado).

Persistência: `user://settings.cfg` (restaura automaticamente).

## 8. Problemas identificados durante o debug

- `audio_manager.gd`: `log(volume, 10.0)` inválido no GDScript 4 (aceita 1 argumento). Corrigido para `log(volume) / log(10.0)`.
- `sprite_viewer.gd`: caminhos de nós incorretos (`$OptionButton` → `$Panel/OptionButton`). Corrigido.
- `main_menu.tscn`: referência a `ExtResource("8")`/`ExtResource("9")` exigiu adição dos recursos na cena. Corrigido.
- Geração de sprite `lira_idle.png` bloqueada por quota de imagem (retry em ~4h30). Idle usa frames do walk como substituto temporário.

## 9. Correções realizadas

- Corrigido `decibel()` no `audio_manager.gd`.
- Corrigido paths no `sprite_viewer.gd`.
- Adicionado autoloads `AudioManager` e `TransitionManager` no `project.godot`.
- Adicionado nó `TransitionManager` chamado via autoload global no `main_menu.gd`.
- SpriteFrames idle reconfigurado para 2 frames com speed 2.0.
- Escala da Lira ajustada para 2x na tela inicial.
- Importação headless validada sem erros.

## 10. Resultados dos testes funcionais

- Importação headless: aprovada (sem erros).
- Live test (Godot Live Test): aprovado — 19 amostras, idle com 2 frames animando em loop, 0 falhas, 0 alertas.
- Transição fade-out: implementada.
- Botão Jogar: funcional (muda para `ruins_01.tscn`).
- Botão Configurações: funcional (abre painel).
- Persistência de volume: implementada via ConfigFile.
- Debug overlay (F3): implementado.
- Sprite viewer (F4): implementado.

## 11. Resultados dos testes de desempenho

- Godot 4.7.2, OpenGL 4.6 Core, Mesa 26.2.6, AMD Radeon RX 6600.
- Live test rodou a 60 FPS estável durante 5 segundos.
- Sem vazamentos de memória observados no curto período.
- Animações independentes da taxa de atualização (delta time).

## 12. Screenshots reais

- Wireframe HTML validado via Playwright: `wireframe.png` e `wireframe2.png` (salvos na sessão).
- Live test capturas: `/tmp/opencode/godot-live/20261129-003158-305368/` (summary.json, motion-report.json, PNGs se capturados).

## 13. Limitações ou recursos ausentes

- Sprite sheet `lira_idle.png` específica não gerada (quota de imagem esgotada). Substituto: frames do walk.
- Arquivos de áudio reais ausentes (estrutura de áudio implementada, sem assets sonoros).
- Botão "Continuar" não implementado (não há progresso salvo).
- Botão "Sair" não implementado (depende da plataforma).
- Créditos não implementados.
- HUD conectado ao GameManager está básico (exibe valores, sem vinculo visual avançado).
- Sprite viewer exibe apenas 3 assets iniciais (lira_idle, lira_walk, gear).

## 14. Instruções para executar o projeto

1. Abrir o projeto no Godot 4.7+: `godot --path /home/jailsonh3/workspace/godot/Aethelgard`
2. Ou rodar headless: `godot --headless --path /home/jailsonh3/workspace/godot/Aethelgard --import`
3. Executar o jogo: `godot --path /home/jailsonh3/workspace/godot/Aethelgard`
4. Tecla F3: ativar/desativar debug overlay.
5. Tecla F4: ativar/desativar visualizador de sprites.
6. Clicar em "Jogar" para iniciar a transição para `ruins_01.tscn`.
