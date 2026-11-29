# APLICAR.MD — Melhorias do Core Gameplay

Este documento registra todas as melhorias aplicadas na branch `fix/core-gameplay` do projeto **Aethelgard — Lira**.

## Resumo das Alterações

### 1. Fragmento — Inimigos (`scripts/fragment.gd`)

| Melhoria | Descrição |
|----------|-----------|
| **Flash visual ao receber dano** | O sprite pisca vermelho por 0.5s quando sofre dano (`flash_timer` + `modulate`) |
| **Flip direcional** | O sprite vira horizontalmente (`sprite.flip_h`) conforme a direção de patrulha ou perseguição |
| **Método `set_time_slow_factor()`** | Permite que o player controle a velocidade dos inimigos durante o Time Slow |
| **Feedback visual de estado** | `sprite.modulate` retorna ao normal após o flash terminar |

### 2. Player — Lira (`scripts/player.gd`)

| Melhoria | Descrição |
|----------|-----------|
| **Efeito visual Time Slow** | `modulate = Color(1, 1, 0.8, 1)` (tom dourado/teal) quando a habilidade está ativa |
| **Flash de ataque** | `modulate = Color(1, 1, 0.8, 1)` durante 0.2s ao executar ataque |
| **Propagação do Time Slow** | `_aplicar_time_slow_inimigos(fator)` avisa todos os inimigos no grupo `"enemies"` para desacelerar |
| **Reset do efeito** | `modulate = Color(1, 1, 1, 1)` após o ataque terminar |

### 3. HUD — Interface (`scripts/hud.gd`)

| Melhoria | Descrição |
|----------|-----------|
| **Barra de energia com cores dinâmicas** | Teal (normal) → Amarelo (< 60%) → Vermelho (< 30%) |
| **Modulação de cor** | `time_bar_fill.modulate` muda conforme o nível de energia |

## Arquivos Modificados

| Arquivo | Alterações |
|---------|------------|
| `scripts/fragment.gd` | Adicionado `flash_timer`, `sprite.modulate`, `sprite.flip_h`, `set_time_slow_factor()` |
| `scripts/player.gd` | Adicionado `_aplicar_time_slow_inimigos()`, `modulate` durante ataque e Time Slow |
| `scripts/hud.gd` | Adicionado `time_bar_fill.modulate` baseado na proporção de energia |

## Como Testar

1. Abra o projeto no Godot 4.7+:
   ```bash
   godot --path /home/jailsonh3/workspace/godot/Aethelgard
   ```

2. Clique em **"Jogar"** na tela inicial.

3. Na Fase 1 (Ruínas Flutuantes):
   - Mova com **A/D** e corra com **Shift**
   - Pule com **Espaço**
   - Ataque com **J** (veja o flash dourado)
   - Ative Time Slow com **K** (veja o tom dourado e inimigos desacelerando)
   - Observe o HUD: barra de energia muda de cor conforme diminui

4. Para ver o debug: pressione **F3**

## Commits Relacionados

- `fix/core-gameplay` — Melhorias no core gameplay (flash, flip, time slow visual, HUD cores)

## Status

✅ Implementado e validado via Godot Live Test  
✅ Importação headless sem erros  
✅ Push para GitHub realizado
