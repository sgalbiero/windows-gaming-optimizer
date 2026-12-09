# Metodologia de medição

## Linha de base

Reinicie apenas se isso fizer parte do protocolo. Registre uptime, versões,
apps abertos, energia, resolução, taxa de atualização e configurações do jogo.
Use gameplay representativo; lobby e menu servem apenas como diagnóstico.

## Experimento A/B

1. Capture duas passagens de linha de base após aquecimento.
2. Altere uma variável ou um grupo inseparável.
3. Repita as mesmas condições e duração.
4. Compare distribuição, não apenas média.
5. Reverta regressões ou resultados inconclusivos.

Métricas preferidas: FPS médio, 1% low, frametime P95/P99, contagem e duração de
hitches, GPU, CPU, RAM livre, paginação, disco e temperaturas. Registre quando
um contador agregado puder exceder 100% ou tiver outra semântica incomum.

## Confiança

- Alta: leitura direta repetida ou teste controlado.
- Média: correlação consistente, mas há variáveis não controladas.
- Baixa: indício único ou inferência de documentação/hardware.

