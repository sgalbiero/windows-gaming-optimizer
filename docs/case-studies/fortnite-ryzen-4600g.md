# Estudo de caso: Fortnite em Ryzen 5 4600G

Caso anonimizado realizado em 7–8 de dezembro de 2026. Ele demonstra o método;
os valores não devem ser copiados cegamente para outro computador.

## Objetivo

Melhorar nitidez e fluidez do Fortnite em 1080p sem sacrificar estabilidade,
latência ou segurança. O usuário preferia um perfil equilibrado, não tudo em Low.

## Inventário validado

| Componente | Observação |
|---|---|
| CPU/GPU | Ryzen 5 4600G, Radeon Vega integrada |
| RAM | 16 GB, 2 x 8 GB, canais A/B, DDR4-2667 |
| Placa-mãe | A520 |
| Armazenamento | SSD SATA de aproximadamente 1 TB |
| Monitor | 1920 x 1080, painel com modo de até 180 Hz |
| Windows | Windows 11 Pro |

Dual channel foi fortemente indicado pela ocupação dos canais, mas uma ferramenta
de hardware/BIOS seria necessária para confirmação absoluta. Sensores térmicos e
SMART detalhado não estavam expostos pelas interfaces consultadas.

## Linha de base e gargalos

- O desktop operava a aproximadamente 60 Hz apesar do modo de 180 Hz disponível.
- A resolução 3D do jogo estava em 51%, produzindo imagem suave em 1080p.
- Houve pressão severa de RAM compartilhada: mínimo inicial observado de 493 MB
  livres e arquivo de paginação em uso.
- Navegador, Discord, Spotify e outras ferramentas concorriam por memória.
- O log do Windows continha oito eventos `disk` ID 153 em sete dias, indicando
  repetição de operações de I/O. `chkdsk /scan` ficou limpo, mas isso não exclui
  cabo SATA, porta, firmware ou mídia.
- O driver gráfico instalado estava atrás da versão WHQL então oferecida, mas
  atualização não foi feita sem autorização e teste A/B.
- O DX12 registrava hitches de criação de PSO/shaders.

Itens de inicialização incomuns e um serviço KMS não assinado foram relatados em
uma trilha de segurança/licenciamento separada. Nada foi removido automaticamente.

## Mudanças aplicadas

1. Criado ponto de restauração e backups de configurações/Registro relevantes.
2. Executado `chkdsk C: /scan`, sem erros ou setores defeituosos reportados.
3. Windows alterado e confirmado em 1920 x 1080 a 180 Hz.
4. Opera foi fechado normalmente durante o teste; Discord permaneceu aberto.
5. Plano de alto desempenho foi usado apenas temporariamente e depois restaurado
   para Equilibrado.
6. AMD Anti-Lag, FreeSync otimizado e demais escolhas já adequadas foram mantidas.
7. Fortnite foi testado em DX12, 60 FPS e escala maior, preservando opções de
   baixo custo visual como distância/texturas em nível 2.

Defender, Firewall, Windows Update, virtualização, anti-cheat e serviços de
desenvolvimento permaneceram intactos.

## Benchmark

### Primeira partida validada a 70%

Trecho pré-eliminação de aproximadamente 130 segundos:

| Métrica | Resultado |
|---|---:|
| GPU média / P95 / máxima | 56% / 80% / 91% |
| CPU total média / máxima | 39,12% / 79% |
| RAM livre média / mínima | 1.149 MB / 707 MB |
| Hitches pré-eliminação | 13; máximo 313,6 ms |
| Hitches na transição de eliminação | 18; máximo 770,7 ms |

O contador cumulativo de PSO passou de 50 para 100. A transição de eliminação foi
tratada separadamente por ser uma carga diferente do gameplay normal.

### Segunda partida a 70%

Nova sessão no dia seguinte, cerca de quatro minutos:

| Métrica | Resultado |
|---|---:|
| GPU média / máxima | 68,44% / 92% |
| CPU total média / máxima | 42,12% / 86% |
| RAM livre média / mínima | 967 MB / 622 MB |
| Hitches | 9; 4 acima de 100 ms; máximo 396 ms |

A frequência aproximada de hitches caiu de 6/min para 2,25/min, sugerindo efeito
de aquecimento/cache. Como mapa, duração e reinício entre dias não foram
perfeitamente controlados, a confiança foi classificada como média.

FPS médio e 1% low não foram capturados por ferramenta adequada. Uma média
histórica do driver não foi usada como comparação A/B.

## Decisão de nitidez

Com pico de GPU de 92% a 70%, subir diretamente a 80% adicionaria cerca de 30,6%
de pixels e poderia saturar a iGPU nos trechos pesados. O perfil final adotou 75%,
aproximadamente 14,8% mais pixels que 70%, com resolução dinâmica habilitada:

```ini
bUseDynamicResolution=True
NeverUpscaledResolutionQuality=75.000000
sg.ResolutionQuality=75
sg.ViewDistanceQuality=2
sg.TextureQuality=2
sg.EffectsQuality=0
sg.ShadingQuality=1
FrameRateLimit=60.000000
PreferredRHI=dx12
```

O usuário relatou melhora substancial antes do último aumento de nitidez. O perfil
de 75% foi aplicado com o jogo fechado; um novo benchmark desse perfil ficou como
próxima etapa e, portanto, não há alegação quantitativa de ganho final.

## Lições generalizáveis

- Corrigir a taxa do monitor pode ter mais impacto percebido que tweaks obscuros.
- iGPU transforma largura de banda e pressão de RAM em gargalos centrais.
- Pico de GPU, não apenas média, deve orientar aumentos de escala.
- Cache de shaders/PSO pede múltiplas passagens.
- Saúde lógica de volume não substitui investigação de eventos de I/O/SMART.
- O estado temporário precisa ser restaurado ao final, mesmo após teste bem-sucedido.

