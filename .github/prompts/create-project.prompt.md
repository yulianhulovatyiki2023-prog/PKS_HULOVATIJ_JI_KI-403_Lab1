---
mode: agent
agent: build-engineer
description: Створює початковий Hello World проєкт (C++) за допомогою skill project-scaffold.
---

# Command: create-project

## Передумови
Виконано `git-init` (існує `.gitignore`).

## Дії
Виконай skill **project-scaffold** з параметрами `language=C++`, `project_name=hello`.
Наявні файли не перезаписуй — лише доповнюй відсутнє.

## Очікувані файли
`src/main.cpp`, `src/mathlib.cpp`, `include/mathlib.hpp`, `README.md`.

## Перевірка
`test -f src/main.cpp && grep -q "main" src/main.cpp`; `grep -q "^build/" .gitignore`.

## При помилці
Повідом, який файл не створено, та зупинись: `create-project: <файл> not created`.
