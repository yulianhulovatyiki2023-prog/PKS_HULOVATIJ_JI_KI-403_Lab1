# Результати локальної перевірки

Середовище: macOS 14.8 (Apple M1, arm64), cmake version 4.5.1, Apple clang version 15.0.0 (clang-1500.3.9.4).

## 1. Складання і тести (`./ci.sh`)
```
[ 28%] Built target hello
[ 71%] Built target unit_tests
Test project <repo>/build
1/1 Test #1: MathTest.BasicAddition ...........   Passed    0.00 sec
100% tests passed out of 1
Total Test time (real) =   0.01 sec
Hello, World!
2 + 3 = 5
```

## 2. Повна перевірка (`bash scripts/check.sh`)
```
== 1. Manifest агента
== 2. Skills
== 3. Commands
== 4. Проєкт, складання, тести
== 5. GitHub Actions
== 6. Git
RESULT: PASS (51/51)
```
Усі пункти мають статус PASS (повний вивід — у запуску команди).

## 3. Реакція на навмисно зламану перевірку
Перевірка виконувалась на копії репозиторію (оригінал не змінювався).

**Експеримент А** — у `src/mathlib.cpp` замінено `return a + b;` на `return a - b;`:
```
  [FAIL] ci.sh завершився з помилкою (див. build_check.log)
[  FAILED  ] MathTest.BasicAddition (0 ms)
  [FAIL] тест BasicAddition пройшов
RESULT: FAIL (49/51 passed, 2 failed)
```
**Експеримент Б** — з `ci.yml` видалено рядок із матрицею ОС:
```
  [FAIL] workflow містить ubuntu-latest
  [FAIL] workflow містить windows-latest
  [FAIL] workflow містить macos-latest
RESULT: FAIL (48/51 passed, 3 failed)
```
Висновок: `check` не оголошує успіх, якщо зламано код, тест або конфігурацію CI.
