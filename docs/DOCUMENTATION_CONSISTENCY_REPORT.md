# Relatório de Consistência Documental

> **Data:** 26 de novembro de 2026  
> **Escopo:** Conciliação entre `docs/DESIGN_SYSTEM_SPEC.md`, `docs/SHARED_COMPONENT_CONTRACTS.md` e `docs/UI_RECONSTRUCTION_AUDIT.md`.

---

## 1. Divergências Identificadas

| Item | `UI_RECONSTRUCTION_AUDIT.md` (Etapa 01) | `SHARED_COMPONENT_CONTRACTS.md` (Etapa 01) | `DESIGN_SYSTEM_SPEC.md` (Etapa 02) |
|---|---|---|---|
| **Paleta de Cores** | Descrevia o estado atual do código (`#101722` navy / `#F2A93B` âmbar) | Listava hipóteses preliminares (`#0B0C0E`–`#121316`, `#FF6B00`/`#FF7A1A`) | Definiu **Obsidian & Ember** (`#0B0C0E`, `#14161A`, `#181B20`, `#20242B`, `#FF6B1A`) |
| **Raios (`AppRadius`)** | Não especificava novos raios | Citava valores atuais (`input: 12`, `dialog: 28`, `bottomSheet: 32`, `dock: 36`) | Definiu novos valores (`input: 14`, `dialog: 24`, `bottomSheet: 28`, `dock: 32` em `VISUAL_COMPONENT_SPEC.md`) |
| **Status de Aprovação** | Registrava ausência da imagem de referência | Registrava tokens como pendentes | Assumiu papel de especificação oficial, mas ainda pendente de implementação em `lib/core/design/` |

---

## 2. Hierarquia Documental Oficial

1. **`docs/DESIGN_SYSTEM_SPEC.md`** — **Fonte única da verdade** para identidade visual, tokens de cor, tipografia, espaçamentos, raios e sombras (**Obsidian & Ember**).
2. **`docs/VISUAL_COMPONENT_SPEC.md`** e **`docs/SHARED_COMPONENT_CONTRACTS.md`** — Consomem `DESIGN_SYSTEM_SPEC.md` para contratos técnicos de componentes compartilhados.
3. **`docs/UI_RECONSTRUCTION_AUDIT.md`** — Registro histórico do estado encontrado no código antes da reconstrução (`#101722` / `#F2A93B`), apontando para `DESIGN_SYSTEM_SPEC.md` como alvo.

> **Estado no código:** Os tokens **Obsidian & Ember** estão **definidos na documentação**, mas **ainda não implementados** em `lib/core/design/app_colors.dart` (que permanece com Conceito B até a execução da Onda 1).

---

## 3. Ações Realizadas
- `docs/SHARED_COMPONENT_CONTRACTS.md` atualizado para remover hipóteses duplicadas e consumir `DESIGN_SYSTEM_SPEC.md`.
- `docs/UI_RECONSTRUCTION_AUDIT.md` atualizado para marcar a seção de tema como estado histórico do código e apontar para `DESIGN_SYSTEM_SPEC.md`.
