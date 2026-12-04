---
name: build-and-test
description: Створює CMakeLists.txt, юніт-тест BasicAddition на GoogleTest і скрипти складання ci.sh / ci.bat. Використовуй для налаштування складання та тестування C++ проєкту.
---

# build-and-test

## Призначення
Налаштувати систему складання **CMake** та автоматичне юніт-тестування (**GoogleTest + CTest**),
а також кросплатформні скрипти запуску складання для CI.

## Коли застосовувати
Команда `create-build` або відповідний крок `init`.

## Входи
| Параметр | За замовчуванням | Опис |
|---|---|---|
| `project_name` | `hello` | назва виконуваного файлу |
| `gtest_version` | `v1.14.0` | тег GoogleTest для `FetchContent` |

## Дії
1. `CMakeLists.txt`: стандарт C++17, бібліотека `mathlib`, виконуваний файл `hello`, `enable_testing()`,
   GoogleTest через `FetchContent`, тест `unit_tests` + `gtest_discover_tests` (на Windows —
   `gtest_force_shared_crt`).
2. `tests/test_basic.cpp`: тест `TEST(MathTest, BasicAddition)` перевіряє `add(2, 3) == 5`, `add(-1, 1) == 0`.
3. `ci.sh` (Linux/macOS): `cmake -S . -B build`, `cmake --build build`, `ctest --test-dir build --output-on-failure`, запуск `hello`.
4. `ci.bat` (Windows): те саме з конфігурацією `Release`.
5. Усі скрипти завершуються з ненульовим кодом при помилці (`set -euo pipefail` / `if errorlevel 1 exit /b 1`).

## Виходи (файли)
`CMakeLists.txt`, `tests/test_basic.cpp`, `ci.sh`, `ci.bat`.

## Перевірки
- `./ci.sh` завершується з кодом 0;
- створено виконуваний файл `build/hello` (`build/Release/hello.exe` на Windows);
- у виводі `ctest` є тест `MathTest.BasicAddition` зі статусом Passed.

## Приклад
Вхід: `project_name=hello` → вихід: після `./ci.sh` у консолі `100% tests passed, 0 tests failed`.

## Типові помилки
- `cmake` не знайдено → зупинись і повідом, що потрібен CMake ≥ 3.14.
- Немає доступу до мережі для `FetchContent` → повідом; не підставляй вигадані шляхи до GoogleTest.
- Тест не проходить → не змінюй очікуване значення; виправ код або повідом про помилку.
