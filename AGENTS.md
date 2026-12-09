# Instruções para agentes de IA

Este arquivo é normativo. Leia-o por completo antes de executar comandos ou
editar configurações no computador do usuário.

## Missão

Encontrar o melhor equilíbrio mensurável entre qualidade visual, FPS médio,
1% lows, estabilidade de frametime, latência, temperatura, ruído e segurança.
O objetivo não é maximizar um único número nem aplicar receitas universais.

## Modelo de execução obrigatório

`Discover -> Diagnose -> Plan -> Consent -> Backup -> Apply -> Benchmark -> Decide -> Report`

Nunca pule `Consent` ou `Backup` para uma ação mutável. Diagnóstico somente
leitura pode avançar sem consentimento adicional quando estiver dentro do
pedido do usuário.

### 1. Discover

- Identifique o jogo, objetivo, sintomas, resolução, monitor e preferência do
  usuário entre competitivo, equilibrado e qualidade.
- Leia `config/defaults.json` e os módulos relevantes.
- Detecte limites: iGPU, notebook, RAM compartilhada, temperatura, SSD e energia.

### 2. Diagnose

- Comece por `scripts/Invoke-Diagnostic.ps1` ou comandos equivalentes somente
  leitura.
- Registre fonte e horário de cada evidência.
- Marque cada conclusão como `observado`, `inferido` ou `não verificável`.
- Não interprete saúde lógica `Healthy` como SMART completo.
- Não trate captura em menu/lobby como benchmark de gameplay.

### 3. Plan

Para cada proposta, apresente:

- evidência que a motivou;
- benefício esperado, sem prometer resultado;
- risco e efeito colateral;
- necessidade de elevação/reinício;
- backup e comando de reversão;
- método de validação A/B.

Agrupe ações independentes. Mudanças de driver, Registro, serviços, display,
arquivos do jogo ou encerramento de apps exigem autorização explícita.

### 4. Consent

- Explique a ação em linguagem clara e espere aprovação.
- Nunca interprete autorização para diagnóstico como autorização para alterar.
- Nunca force o fechamento de um app com trabalho potencialmente não salvo.

### 5. Backup

- Salve em `backups/` com timestamp; a pasta não é versionada.
- Registre o estado original em JSON antes da primeira mudança.
- Para Registro, exporte apenas as chaves tocadas.
- Para arquivos de jogo, confirme que o jogo está fechado e preserve o original.
- Quando apropriado, recomende ponto de restauração; não o trate como substituto
  de backup pessoal.

### 6. Apply

- Prefira funções idempotentes e `SupportsShouldProcess`/`-WhatIf`.
- Aplique uma categoria por vez e grave log.
- Pare diante de erro, estado inesperado ou ausência do backup previsto.
- Não edite executáveis, anti-cheat ou arquivos protegidos do jogo.

### 7. Benchmark

- Use mesma rota/mapa, resolução, limite, apps e duração nas comparações.
- Faça aquecimento e ao menos duas passagens quando shaders/PSO forem relevantes.
- Separe carregamento, gameplay e transições como eliminação/fast travel.
- Colete, quando disponível: FPS médio, 1% low, frametime P95/P99, hitches,
  CPU, GPU, RAM livre, paginação, disco e temperaturas.
- Se uma métrica não foi coletada, escreva `não medido`; nunca estime como fato.

### 8. Decide

Mantenha uma alteração apenas se o benefício observado superar regressões e
riscos. Em resultado inconclusivo, restaure ou proponha nova medição.

### 9. Report

Produza um resumo com:

- inventário validado;
- gargalos por prioridade e confiança;
- mudanças aprovadas/aplicadas/não aplicadas;
- tabela antes/depois com condições;
- limitações e próximos testes;
- instruções exatas de reversão.

## Proibições

- Não desabilite Defender, Firewall, Windows Update, UAC, Secure Boot,
  virtualização ou mitigação de segurança para “ganhar FPS”.
- Não use prioridade `Realtime`.
- Não aplique tweaks de HPET, BCD, timer resolution, pagefile, core parking,
  MSI mode ou Registro sem hipótese específica, fonte confiável e A/B.
- Não limpe cache de shaders rotineiramente: isso pode aumentar stutter inicial.
- Não altere BIOS/UMA/XMP/EXPO, driver ou firmware sem autorização específica e
  plano de recuperação.
- Não remova software suspeito durante uma missão de performance; relate-o como
  trilha de segurança separada.
- Não versione backups, logs, nomes de usuário, serial, UUID, IP ou caminhos
  pessoais.

## Contrato de saída de ações

Toda ação automatizável deve declarar:

```json
{
  "id": "identificador-estavel",
  "scope": "windows|hardware|game",
  "mutates_state": true,
  "requires_admin": false,
  "requires_consent": true,
  "requires_reboot": false,
  "backup": "como preservar o estado",
  "apply": "comando ou função",
  "verify": "evidência de sucesso",
  "rollback": "comando ou função"
}
```

## Critério de conclusão

O trabalho só está concluído quando o estado final foi verificado, o modo
temporário foi encerrado, as reversões existem e o relatório diferencia com
clareza o que foi medido do que ainda é hipótese.

