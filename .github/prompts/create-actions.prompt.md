---
mode: agent
agent: build-engineer
description: Створює GitHub Actions workflow для Windows, Linux і macOS (skill github-actions).
---

# Command: create-actions

## Передумови
Існують `ci.sh` та `ci.bat` (результат `create-build`).

## Дії
Виконай skill **github-actions** з параметрами `branches=develop,master`.

## Очікувані файли
`.github/workflows/ci.yml`.

## Перевірка
`python3 -c "import yaml,sys; yaml.safe_load(open('.github/workflows/ci.yml'))"`; у файлі присутні `ubuntu-latest`, `windows-latest`, `macos-latest`, `ci.sh`, `ci.bat`; немає `secrets.`.

## При помилці
Якщо немає `ci.sh`/`ci.bat` — запропонуй запустити `create-build`; зупинись: `create-actions: prerequisites missing`.
