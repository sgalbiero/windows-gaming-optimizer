# Arquitetura

O núcleo contém política, coleta e ciclo de mudança. Módulos acrescentam
conhecimento específico sem substituir as regras de `AGENTS.md`.

```text
config/defaults.json
        |
        v
diagnóstico -> relatório -> plano/consentimento -> backup
                                              |
                                              v
                                      módulos aplicáveis
                                              |
                                              v
                                  benchmark -> manter/reverter
```

- `modules/windows`: comportamento do sistema operacional.
- `modules/hardware`: particularidades de GPU/iGPU e plataforma.
- `modules/games`: arquivos, renderizadores e perfis por jogo.
- `scripts`: implementação pequena, auditável e independente de IDE.

Uma ação deve ser autocontida, idempotente, verificável e reversível. Dados de
execução pertencem a `logs/`, `reports/` e `backups/`, todos locais.

