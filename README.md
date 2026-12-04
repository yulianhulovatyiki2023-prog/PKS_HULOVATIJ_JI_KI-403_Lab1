# Лабораторна робота № 1 — Проєктування AI-агента для автоматизації розробки та CI/CD

| | |
|---|---|
| **ПІП** | Гульоватий Ю.І. |
| **Група** | КІ-403 |
| **Номер у списку** | 7 |
| **Варіант** | 1 — C++, CMake, GoogleTest / CTest |
| **Reviewer (викладач)** | `andrii-s-spitzer-lpnu-ua` |

## Опис проєкту
Кросплатформний проєкт **Hello World** мовою C++17: бібліотека `mathlib` (функція `add`), виконуваний
файл `hello` та юніт-тест `MathTest.BasicAddition` (GoogleTest, CTest). Складання — **CMake**,
CI — **GitHub Actions** (Windows, Linux, macOS).

Увесь проєкт створюється **AI-агентом `build-engineer`** (skills + commands + orchestrator).

## AI-агент
| Файл | Роль |
|---|---|
| `.github/agents/build-engineer.agent.md` | agent manifest: роль, правила, заборони, критерії завершення |
| `.github/skills/project-scaffold/SKILL.md` | створення каркаса проєкту |
| `.github/skills/build-and-test/SKILL.md` | CMake, тест, `ci.sh` / `ci.bat` |
| `.github/skills/github-actions/SKILL.md` | workflow `ci.yml` |
| `.github/prompts/*.prompt.md` | commands: `git-init`, `create-project`, `create-build`, `create-actions`, `check`, `init` |
| `scripts/check.sh` | детермінована перевірка, яку виконує command `check` |

### Запуск агента
У VS Code з GitHub Copilot Chat (режим **Agent**) у корені репозиторію:

```
/init
```

Або окремі кроки: `/git-init`, `/create-project`, `/create-build`, `/create-actions`, `/check`.
Детальніше — у [docs/usage.md](docs/usage.md), архітектура — у [docs/architecture.md](docs/architecture.md).

## Запуск проєкту (збірка та тести)
Потрібні: CMake ≥ 3.14, компілятор C++17, доступ до мережі (завантаження GoogleTest).

```bash
./ci.sh          # Linux / macOS
ci.bat           # Windows
./build/hello    # запуск програми (Windows: build\Release\hello.exe)
```

## Перевірка
```bash
bash scripts/check.sh
```
Очікуваний результат: `RESULT: PASS`.

## Гілки
- `develop` — агент з інструкціями (без згенерованого проєкту); запуск `init` відтворює результат;
- `feature/hello-world` — повний проєкт, тести, CI.
