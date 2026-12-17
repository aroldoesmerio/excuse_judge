---
trigger: model_decision
description: Regras específicas para alterações, testes e execução local do backend TypeScript/Cloudflare Worker em backend/.
---

# Regras do Backend (`backend/`)

* **Isolamento de dependências:** `backend/` possui seu próprio `package.json`, `package-lock.json` e `node_modules/`. Nunca adicione `package.json` ou `node_modules/` na raiz do repositório.
* **Proteção de segredos:** Nunca leia, imprima ou faça commit do conteúdo de `backend/.dev.vars`. Verifique apenas sua existência (`Test-Path backend/.dev.vars`) quando necessário.
* **Execução local com custo zero:** Para testar o Worker localmente sem chamadas reais ao Gemini, execute `npm.cmd run dev:mock` dentro de `backend/` (`MOCK_MODE=true` na porta `8787`). Nunca execute `wrangler deploy` sem autorização explícita do usuário.
* **Contrato HTTP com o Flutter:** Preserve a compatibilidade da resposta de `POST /judge` com `VerdictModel.fromJson` (`credibility`, `creativity`, `excuseLevel` entre `0` e `100`; `verdict` em `ABSOLVIDO`, `CULPADO` ou `PARCIALMENTE CULPADO`; `justification` e `punishment` não vazios) e os headers CORS para origens `localhost`.
* **Validação obrigatória:** Após editar `backend/`, execute dentro de `backend/`:
  * `npm.cmd test` (todos os testes devem rodar sem chamadas reais ao Gemini, usando mock de `fetch`).
  * `node .\node_modules\typescript\bin\tsc --noEmit` (garantir tipagem sem erros).
