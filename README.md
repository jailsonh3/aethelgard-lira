# 🗡️ Aethelgard — Lira

> Um jogo de ação-plataforma 2D em pixel art sobre uma Guardiã do Tempo em um mundo em colapso.

<div align="center">

[![Godot 4.7](https://img.shields.io/badge/Godot-4.7-blue?logo=godot)](https://godotengine.org/)
[![GDScript](https://img.shields.io/badge/GDScript-4.7-blue?logo=godot)](https://docs.godotengine.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: Linux/Windows/macOS](https://img.shields.io/badge/Platform-Linux%7CWindows%7CmacOS-green)](https://godotengine.org/)

</div>

---

## 📖 História

O mundo de **Aethelgard** está em colapso. Há séculos, as quatro grandes **"Engrenagens do Tempo"**, que garantiam o equilíbrio da realidade, foram quebradas pelo tirânico **Imperador Syn**. Com isso, o mundo fragmentou-se em ilhas flutuantes e a natureza corrompeu-se, criando criaturas sombrias chamadas **"Fragmentos"**.

Você é **Lira**, uma jovem Guardiã do Tempo novata que utiliza um **relógio de bolso mágico ancestral** e uma **lâmina leve**. Sua missão é viajar pelas ruínas de Aethelgard, derrotar os Fragmentos e restaurar as Engrenagens antes que a **"Quebra Final"** consuma o último resquício de esperança.

---

## 🎮 Como Jogar

### Requisitos
- [Godot Engine 4.7+](https://godotengine.org/download)

### Executar
```bash
# Clone o repositório
git clone https://github.com/jailsonh3/aethelgard-lira.git
cd aethelgard-lira

# Abra no editor Godot
godot --path .

# Ou execute diretamente
godot --path .
```

### Controles

| Tecla | Ação |
|-------|------|
| `A` / `←` | Caminhar esquerda |
| `D` / `→` | Caminhar direita |
| `Shift` | Correr |
| `Espaço` | Pular |
| `J` | Ataque com a espada |
| `K` | Ativar Time Slow |
| `E` | Interagir / Coletar |
| `Tab` | Guia de controles |
| `Esc` | Pausar / Menu de pausa |
| `F3` | Debug Mode |
| `F11` | Tela cheia |

---

## ✨ Características

### 👤 Personagem Principal — Lira
- **Idle**: Respiração sutil, capa ao vento
- **Walk/Run**: Animações fluidas de locomoção
- **Jump**: Salto com coyote time e jump buffer
- **Attack**: Ataque com a Lâmina Leve (6 frames)
- **Time Slow**: Desacelera inimigos usando o relógio de bolso
- **Hurt/Death**: Animações de dano e derrota

### 👾 Inimigos — Fragmentos
- **Fragmento Básico**: Patrulha simples, perseguição moderada
- **Fragmento Rápido**: Investidas ágeis, alta velocidade
- **Fragmento Tank**: Alta resistência, ataques fortes, presença imponente

### 🌍 Mundo
- **Ruínas Flutuantes**: Plataformas de pedra em diferentes alturas
- **Parallax**: 3 camadas de profundidade (céu, engrenagens celestiais, ruínas)
- **Engrenagens do Tempo**: Coletáveis espalhados pelo cenário
- **Transições**: Portais entre regiões

### 🖥️ Interface
- **HUD**: Vida (5 corações), energia temporal, engrenagens coletadas
- **Menu Inicial**: Tela animada com título, subtítulo e botões funcionais
- **Configurações**: Áudio, vídeo, acessibilidade (persistentes)
- **Créditos**: Informações do projeto e licenças
- **Debug Overlay (F3)**: FPS, posição, física, animações

---

## 🛠️ Estrutura do Projeto

```
Aethelgard/
├── assets/          # Sprites, backgrounds, tilesets, fontes, UI
├── scenes/          # Cenas Godot (.tscn)
├── scripts/         # Scripts GDScript
├── docs/            # Documentação técnica e wireframes
├── tools/           # Ferramentas auxiliares (wireframe HTML)
├── project.godot    # Configuração do projeto
├── AGENTS.md        # Guia para agentes de IA
└── README.md        # Este arquivo
```

---

## 🚀 Desenvolvimento

Este projeto foi desenvolvido com foco em:

- **Pixel Art**: Renderização nítida com Nearest Neighbor
- **Pixel Perfect**: Proporções preservadas em todas as resoluções
- **Mecânicas Fluídas**: Coyote time, jump buffer, ataque sincronizado
- **Sistema de Áudio**: Gerenciamento de volumes persistentes
- **Testes**: Validação com Godot Live Test e Playwright

### Scripts Principais

| Script | Responsabilidade |
|--------|------------------|
| `player.gd` | Jogador: movimento, combate, time slow |
| `fragment.gd` | IA dos inimigos: 8 estados de comportamento |
| `game_manager.gd` | Estado global: vida, tempo, engrenagens |
| `settings_manager.gd` | Configurações persistentes |
| `transition_manager.gd` | Transições fade-out entre fases |
| `hud.gd` | Interface: vida, energia, engrenagens |
| `terrain_builder.gd` | Construção do terreno com tiles |

---

## 📸 Screenshots

<div align="center">
  <img src="https://via.placeholder.com/960x540?text=Tela+Inicial+Aethelgard" alt="Tela Inicial" width="480"/>
  <img src="https://via.placeholder.com/960x540?text=Fase+1+-+Ruinas+Flutuantes" alt="Fase 1" width="480"/>
</div>

---

## 🤝 Contribuição

Contribuições são bem-vindas! Para contribuir:

1. Faça um fork do repositório
2. Crie uma branch: `git checkout -b feature/sua-feature`
3. Commit suas mudanças: `git commit -m 'feat: sua mensagem'`
4. Push para a branch: `git push origin feature/sua-feature`
5. Abra um Pull Request

---

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

---

<div align="center">
  <p>Desenvolvido com ❤️ e Godot Engine</p>
  <p><strong>Aethelgard — Lira</strong> — Restaure o equilíbrio do tempo.</p>
</div>
