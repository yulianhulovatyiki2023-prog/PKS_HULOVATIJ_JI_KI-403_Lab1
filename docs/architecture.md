# Архітектура AI-агента `build-engineer`

## 1. Які проблеми вирішує агент
Ручне створення кросплатформного проєкту (структура, CMake, тести, CI для трьох ОС) повторюване й
схильне до помилок. Агент перетворює вимоги на відтворюваний процес: той самий запуск `init` у
порожньому репозиторії завжди дає той самий проєкт, а `check` доводить, що результат коректний.

## 2. Складові та їх взаємодія
```
                         ┌───────────────────────────────┐
  користувач ── /init ──▶│ init (orchestrator)           │
                         └──────────────┬────────────────┘
                                        │ послідовно, зупинка при помилці
        ┌─────────────┬─────────────┬───┴──────────┬─────────────┐
        ▼             ▼             ▼              ▼             ▼
   git-init   create-project  create-build  create-actions    check
                      │             │              │             │
                      ▼             ▼              ▼             ▼
               project-scaffold build-and-test github-actions scripts/check.sh
                  (skill)        (skill)        (skill)      (read-only)
```

| Елемент | Файл | Відповідальність |
|---|---|---|
| Agent manifest | `.github/agents/build-engineer.agent.md` | роль, область роботи, правила, заборони, критерії завершення |
| Skill `project-scaffold` | `.github/skills/project-scaffold/SKILL.md` | каркас: `src/`, `include/`, `README.md`, `.gitignore` |
| Skill `build-and-test` | `.github/skills/build-and-test/SKILL.md` | `CMakeLists.txt`, тест `BasicAddition`, `ci.sh`, `ci.bat` |
| Skill `github-actions` | `.github/skills/github-actions/SKILL.md` | `.github/workflows/ci.yml` |
| Command `git-init` | `.github/prompts/git-init.prompt.md` | Git, `.gitignore`, стан |
| Command `create-project` | `.github/prompts/create-project.prompt.md` | викликає `project-scaffold` |
| Command `create-build` | `.github/prompts/create-build.prompt.md` | викликає `build-and-test` |
| Command `create-actions` | `.github/prompts/create-actions.prompt.md` | викликає `github-actions` |
| Command `check` | `.github/prompts/check.prompt.md` | перевіряє, нічого не змінює |
| Orchestrator `init` | `.github/prompts/init.prompt.md` | запускає п'ять команд у порядку |

## 3. Дані між етапами
Етапи не мають прихованого стану: результат кожного кроку — **файли в репозиторії**.

| Крок | Створює | Наступний крок використовує |
|---|---|---|
| `git-init` | `.git/`, `.gitignore` | `create-project` (дописує README) |
| `create-project` | `src/main.cpp`, `src/mathlib.cpp`, `include/mathlib.hpp`, `README.md` | `create-build` (збирає ці файли) |
| `create-build` | `CMakeLists.txt`, `tests/test_basic.cpp`, `ci.sh`, `ci.bat` | `create-actions` (викликає скрипти) |
| `create-actions` | `.github/workflows/ci.yml` | `check` |
| `check` | лише звіт `RESULT: PASS/FAIL` | — |

## 4. Обробка помилок оркестратором
- Перед кроком перевіряються передумови, після кроку — його «Перевірка».
- При першій помилці `init` **зупиняється**, повідомляє крок, невдалу перевірку й дію для виправлення; наступні кроки не запускаються.
- Успіх оголошується лише після `RESULT: PASS` від `check`.
- Ідемпотентність: наявні файли оновлюються (дописується відсутнє), а не перезаписуються.

## 5. Відповідність файлів ролям (для Copilot / VS Code)
Використано стандартні для GitHub Copilot розташування: `.github/agents/*.agent.md` (manifest),
`.github/prompts/*.prompt.md` (commands — викликаються як `/<назва>`), `.github/skills/*/SKILL.md` (skills).

## 6. Обмеження агента
- Підтримується лише C++/CMake/GoogleTest.
- Для `FetchContent` потрібен доступ до мережі.
- Агент не виконує `git push`, не створює Pull Request і не запускає GitHub Actions — це робить користувач.
- Результат `ci.yml` перевіряється локально лише синтаксично; фактичний запуск на трьох ОС — у GitHub.
