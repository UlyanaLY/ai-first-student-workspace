# ai-first-student-workspace

Учебный workspace курса **AI-first QA**: takeaway Java/Spring + React + Selenide, плюс rules / skills / RAG.

Домашка одним запросом: [HOMEWORK.md](HOMEWORK.md) — сначала **Fork**, потом clone своего форка.

```bash
# Fork на GitHub, затем:
git clone https://github.com/<your-login>/ai-first-student-workspace.git
cd ai-first-student-workspace
./scripts/stand-up-colima.sh   # Colima + compose (macOS)
```

| Role | Folder |
|------|--------|
| Backend | `backend-java-spring/` |
| Frontend | `frontend-typescript-react/` (`vendor/` — запечённый design-system runtime) |
| Tests | `tests-java-gradle-junit5-allure3-selenide/` |

```bash
curl -sf http://127.0.0.1:8800/api/health
# UI same-origin (SPA + /api): http://127.0.0.1:9821/
# UI container only:          http://127.0.0.1:9811/
```

Colima: `brew install colima docker`. Скрипт `./scripts/stand-up-colima.sh` поднимает VM, переключает `docker context use colima`, собирает compose и ждёт health.

Tests (gateway already up):

```bash
cd tests-java-gradle-junit5-allure3-selenide
./gradlew test -Denv=multistack_ci -DincludeTags=e2e -DexcludeTags=screenshot,mock
```

CI: `.github/workflows/ci.yml` (SSOT in hub ethalon `_ethalon/singlestack_github.yml`).  
Prod: [https://ai-first.autotests.ai/](https://ai-first.autotests.ai/) (`-Denv=multistack_prod`).  
Stage: [https://stage.ai-first.autotests.ai/](https://stage.ai-first.autotests.ai/) (`-Denv=multistack_stage`).

Maintainers: refresh from the hub ethalon in the zero-design-system monorepo:

```bash
./generators/render/render.sh --preset singlestack
```
