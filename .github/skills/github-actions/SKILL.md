---
name: github-actions
description: Створює .github/workflows/ci.yml з однією job та матрицею ubuntu-latest, windows-latest, macos-latest, яка лише викликає ci.sh / ci.bat. Використовуй для налаштування CI.
---

# github-actions

## Призначення
Налаштувати GitHub Actions workflow, що збирає та тестує проєкт на Windows, Linux і macOS.

## Коли застосовувати
Команда `create-actions` або відповідний крок `init`. Передумова: існують `ci.sh` і `ci.bat`.

## Входи
| Параметр | За замовчуванням | Опис |
|---|---|---|
| `branches` | `develop`, `master` | гілки для `push` та `pull_request` |

## Дії
1. Створи `.github/workflows/ci.yml` з тригерами `push` і `pull_request` для `develop` та `master`.
2. Одна job `build-and-test` з `strategy.matrix.os: [ubuntu-latest, windows-latest, macos-latest]`, `fail-fast: false`. Якщо runner macos-latest недоступний у черзі, замінити на конкретну версію (наприклад, `macos-14`).
3. Кроки: `actions/checkout@v4`; `Build and test` — `./ci.sh` (Linux/macOS) або `ci.bat` (Windows) через `if: runner.os`;
   `actions/upload-artifact@v4` — збереження виконуваного файлу `hello` для кожної ОС.
4. Workflow **не містить** логіки збирання — лише виклик скриптів; **не містить** секретів.
5. Дозволи — мінімальні: `permissions: contents: read`.

## Виходи (файли)
`.github/workflows/ci.yml`.

## Перевірки
- YAML валідний (парситься без помилок);
- у workflow присутні всі три ОС;
- є виклики `ci.sh` та `ci.bat`;
- відсутні `secrets.` та токени.

## Приклад
Вхід: `branches=develop,master` → вихід: три job-запуски у вкладці Actions: ubuntu, windows, macos.

## Типові помилки
- Немає `ci.sh`/`ci.bat` → спершу виконай `create-build`.
- Відступи YAML порушені → перевір парсером (`python -c "import yaml; yaml.safe_load(open(...))"`).
