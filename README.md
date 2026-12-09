# Windows Gaming Optimizer

Kit orientado a agentes de IA para diagnosticar, otimizar e validar PCs com
Windows 11 para jogos. O projeto prioriza evidência, consentimento, mudanças
reversíveis e comparação antes/depois — não uma coleção de “tweaks” universais.

> Estado: versão inicial, derivada de uma otimização real em um Ryzen 5 4600G
> com gráficos integrados. Use primeiro em modo de diagnóstico e revise cada
> proposta antes de aplicá-la.

## Princípios

1. Medir antes de alterar.
2. Separar fato, hipótese e recomendação.
3. Pedir consentimento antes de qualquer mudança de estado.
4. Criar backup e plano de reversão antes de aplicar.
5. Alterar uma variável por rodada sempre que possível.
6. Manter somente mudanças com benefício observado.
7. Não enfraquecer segurança, estabilidade ou integridade do sistema.

## Uso rápido com um agente de IA

Clone ou abra a pasta no seu IDE e peça:

```text
Leia AGENTS.md por completo. Execute somente a fase Diagnose.
Gere um relatório, classifique os gargalos por evidência e proponha um plano.
Não altere o computador sem minha aprovação explícita.
```

Depois de revisar o relatório:

```text
Siga a fase Plan de AGENTS.md. Mostre mudança, benefício esperado, risco,
pré-condições, backup e reversão. Aguarde minha autorização por grupo.
```

## Comandos

```powershell
# Diagnóstico somente leitura
powershell -ExecutionPolicy Bypass -File .\scripts\Invoke-Diagnostic.ps1

# Simulação do modo temporário
powershell -ExecutionPolicy Bypass -File .\scripts\Start-GamingMode.ps1 -WhatIf

# Aplicação interativa e reversão
powershell -ExecutionPolicy Bypass -File .\scripts\Start-GamingMode.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\Stop-GamingMode.ps1

# Validação do repositório
powershell -ExecutionPolicy Bypass -File .\scripts\Test-Repository.ps1
```

## Estrutura

- `AGENTS.md`: contrato operacional para agentes de IA.
- `config/defaults.json`: política padrão e limites de segurança.
- `docs/`: método, segurança, arquitetura e estudo de caso real.
- `modules/`: conhecimento específico por sistema, hardware e jogo.
- `scripts/`: diagnóstico, modo temporário, reversão e validação.
- `tasks/`: prompts prontos para cada fase.
- `tests/`: verificações automatizadas.

## O que este projeto não faz

- Não desativa Defender, Firewall, Windows Update ou mitigação de segurança.
- Não aplica tweaks globais de HPET, timers, MSI mode ou prioridade Realtime.
- Não altera BIOS, drivers ou firmware automaticamente.
- Não mata processos à força por padrão.
- Não promete FPS sem benchmark comparável.

Veja [docs/case-studies/fortnite-ryzen-4600g.md](docs/case-studies/fortnite-ryzen-4600g.md)
para a experiência que originou o projeto.

