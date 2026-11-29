# Aethelgard — Lira

## Lore do Jogo

O mundo de **Aethelgard** está em colapso. Há séculos, as quatro grandes **"Engrenagens do Tempo"**, que garantiam o equilíbrio da realidade, foram quebradas pelo tirânico **Imperador Syn**. Com isso, o mundo fragmentou-se em ilhas flutuantes e a natureza corrompeu-se, criando criaturas sombrias chamadas **"Fragmentos"**.

Você é **Lira**, uma jovem Guardiã do Tempo novata que utiliza um relógio de bolso mágico ancestral e uma lâmina leve. Sua missão é viajar pelas ruínas de Aethelgard, derrotar os Fragmentos e restaurar as Engrenagens antes que a **"Quebra Final"** consuma o último resquício de esperança.

## Estrutura do Projeto

```
Aethelgard/
├── project.godot              # Configuração do projeto Godot 4.7
├── AGENTS.md                  # Este documento (lore + estrutura)
├── README.md                  # Documentação principal do projeto
├── .gitignore                 # Arquivos ignorados pelo Git
├── docs/
│   ├── RELATORIO_TECNICO.md   # Relatório técnico de implementação
│   └── ui_wireframe.md        # Wireframe da tela inicial
├── assets/
│   ├── backgrounds/           # Camadas de parallax (6 imagens)
│   ├── fonts/                 # PressStart2P-Regular.ttf (fonte pixel)
│   ├── sprites/
│   │   ├── lira/              # Sprite sheets do jogador (idle, walk, run, jump, attack, time_slow, hurt, death)
│   │   ├── enemies/           # Fragmentos (basic, fast, tank)
│   │   └── items/             # Engrenagem do Tempo, relógio de bolso, lâmina leve
│   ├── tilesets/              # Tileset Ruínas Flutuantes (16x16)
│   └── ui/                    # Coração, engrenagem UI, barra de tempo
├── scenes/
│   ├── main_menu.tscn         # Tela inicial (parallax, título, botões)
│   ├── main_menu_wireframe.tscn # Wireframe do menu
│   ├── credits.tscn           # Tela de créditos
│   ├── settings_panel.tscn    # Menu de configurações
│   ├── ruins_01.tscn          # Fase 1 — Ruínas Flutuantes
│   ├── ruins_02.tscn          # Fase 2 (estrutura base)
│   ├── boss_arena.tscn        # Arena do boss (estrutura base)
│   ├── player.tscn            # Cena do jogador
│   ├── fragment.tscn          # Cena do inimigo Fragmento
│   ├── hud.tscn               # HUD (vida, tempo, engrenagens)
│   ├── attack_hitbox.tscn     # Hitbox da espada
│   ├── debug_overlay.tscn     # Overlay de debug (F3)
│   └── sprite_viewer.tscn     # Visualizador de sprites (F4)
├── scripts/
│   ├── game_manager.gd        # Estado do jogo (vida, tempo, engrenagens)
│   ├── settings_manager.gd    # Persistência de configurações
│   ├── audio_manager.gd       # Gerenciamento de áudio
│   ├── transition_manager.gd  # Transições fade-out
│   ├── logger.gd              # Logs estruturados
│   ├── player.gd              # Jogador (movimento, combate, time slow)
│   ├── fragment.gd            # IA dos inimigos (8 estados)
│   ├── hud.gd                 # Atualização do HUD
│   ├── gear.gd                # Coleta de engrenagem
│   ├── portal.gd              # Transição entre fases
│   ├── attack_hitbox.gd       # Lógica da hitbox de ataque
│   ├── terrain_builder.gd     # Construção do terreno com tiles
│   ├── sprite_viewer.gd       # Visualizador de sprites
│   ├── debug_overlay.gd       # Overlay de debug
│   ├── credits.gd             # Lógica dos créditos
│   ├── settings_panel.gd      # Lógica das configurações
│   └── main_menu.gd           # Lógica do menu inicial
└── tools/
    └── wireframe/
        └── index.html         # Wireframe HTML para validação visual
```

## Tecnologias

- **Engine:** Godot 4.7.2 (GL Compatibility)
- **Linguagem:** GDScript
- **Renderização:** 2D, Pixel Perfect, Nearest Neighbor
- **Resolução:** 960×540 (16:9)
- **Controle de versão:** Git + GitHub

## Principais Mecânicas

- Movimento (caminhada/corrida), pulo com coyote time e jump buffer
- Ataque corpo a corpo com a Lâmina Leve (hitbox sincronizada)
- Poder temporal Time Slow (desacelera inimigos, consome energia)
- IA dos Fragmentos (patrulha, detecção, perseguição, ataque, dano, morte)
- Coleta de Engrenagens do Tempo
- HUD com vida (5 corações), energia temporal e engrenagens coletadas
- Câmera seguindo o jogador com limites
- Parallax de 3 camadas
- Menu inicial, configurações persistentes, créditos, debug overlay (F3)
- Transições fade-out entre fases

## Comandos Úteis

```bash
# Abrir no editor Godot
godot --path .

# Importar assets headless
godot --headless --path . --import

# Executar o jogo
godot --path .

# Executar testes headless
godot --headless --path . --script res://tests/test_*.gd
```

## Contribuição

1. Faça um fork do repositório
2. Crie uma branch para sua feature (`git checkout -b feature/minha-feature`)
3. Commit suas mudanças (`git commit -m 'feat: adiciona nova funcionalidade'`)
4. Push para a branch (`git push origin feature/minha-feature`)
5. Abra um Pull Request

## Licença

Este projeto está sob a licença MIT.
