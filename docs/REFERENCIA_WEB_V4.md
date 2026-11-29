# Aethelgard — Lira | Referência Web V4.1 para Godot

## Estado e preservação
Base: fix/core-gameplay (0387931898739ed6486c689025ef50f2088daf08). Main preservada.
Referência publicada: https://aethelgard-lira-web.vercel.app
Projeto Vercel: aethelgard-lira-web. Último deployment identificado: dpl_7Eue8Fw69tF2oqEqS2F6N2gjDroL, READY; versão exata não confirmada.
A Web Canvas é referência independente, não exportação Godot. Recuperar HTML V4 integral antes de substituir produção. Não gerar novas artes. Preservar composição aprovada do menu, melhorar assets, fontes, bordas, luz e animações.

## Contrato de entrada
| Ação | PC | Gamepad padrão | Touch |
|---|---|---|---|
| Movimento | A/D, setas | eixo 0, D-pad | joystick |
| Salto | Espaço/W | A/Cruz | salto |
| Ataque | J, clique esquerdo | X/Quadrado | espada |
| Pulso | F, clique direito | RT/R2 | pulso |
| Slow | Q/K | Y/Triângulo | relógio |
| Dash | Shift/R | RB/R1 | dash |
| Interagir | E | B/Círculo | contextual |
| Pausa | Esc | Start | engrenagem |

Usar estado de ações comum a teclado, Gamepad API e Pointer Events com IDs independentes. Deadzone inicial 0,2; limpar entradas ao perder foco, desconectar controle ou receber pointercancel. Multitouch para movimento + salto/ataque. Exibir controles touch em dispositivos apropriados; oferecer alternância manual. Fullscreen por gesto e fallback de rotação.

## Arte e composição
Reutilizar atlas originais, nearest neighbor, pivôs alinhados aos pés, sem substituir cena por mockup estático. Preservar layout do menu. Animar engrenagens, parallax, cachoeiras, portais, luzes e feedback de botões. Separar HUD de mundo. Manter efeitos discretos e opção de reduzir movimento.

## Referência para implementação Godot
Mapear ações para InputMap; CharacterBody2D para Lira/inimigos; AnimatedSprite2D/SpriteFrames para estados; AtlasTexture e TileMapLayer para cenário; Area2D para interações/hitboxes; Parallax2D para fundos; CanvasLayer/Control para HUD; TouchScreenButton para mobile. Preservar autoloads e saves. Portar geometria, pivôs, parâmetros de física, quests e puzzles a partir da versão Web validada. Manter fontes Web em web/ e assets novos em assets/v4/ sem sobrescrever originais.

## Aceitação
Testar campanha inteira sem teleporte: Ruínas Flutuantes, Santuário dos Ecos, Templo do Último Segundo; quatro engrenagens, NPCs, mecanismos e chefes. Testar teclado, gamepad físico, multitouch, pausa, perda de foco, saves, resize e desempenho. Registrar versão, SHA, URL de preview, resultados e limitações antes de promover produção.

## Estado desta entrega
Solicitado: refinamento visual e controles PC/gamepad/mobile, referência para Godot.
Implementado: somente este contrato de continuidade; código V4 ainda não recuperado.
Testado: nenhum novo teste funcional.
Publicado: produção anterior preservada; nenhuma atualização Web nesta entrega.
