---
mode: agent
agent: build-engineer
description: Створює конфігурацію складання CMake, тест BasicAddition та скрипти ci.sh/ci.bat (skill build-and-test).
---

# Command: create-build

## Передумови
Існують `src/main.cpp`, `src/mathlib.cpp`, `include/mathlib.hpp` (результат `create-project`).

## Дії
Виконай skill **build-and-test** з параметрами `project_name=hello`, `gtest_version=v1.14.0`.
Після створення файлів виконай локально `./ci.sh` (на Windows — `ci.bat`).

## Очікувані файли
`CMakeLists.txt`, `tests/test_basic.cpp`, `ci.sh`, `ci.bat`.

## Перевірка
`./ci.sh` завершується кодом 0; у виводі є `BasicAddition` та `100% tests passed`; існує виконуваний файл `build/hello`.

## При помилці
Покажи останні 30 рядків виводу складання, не змінюй тест, щоб він «пройшов», зупинись: `create-build: build or tests failed`.
