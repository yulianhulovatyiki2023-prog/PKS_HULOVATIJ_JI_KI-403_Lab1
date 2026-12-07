#!/usr/bin/env bash
# Команда check: ТІЛЬКИ перевіряє (нічого не змінює у вихідних файлах проєкту).
# Складання виконується в каталозі build/, який ігнорується Git.
set -u
cd "$(dirname "$0")/.."
pass=0; fail=0
ok()   { echo "  [PASS] $1"; pass=$((pass+1)); }
bad()  { echo "  [FAIL] $1"; fail=$((fail+1)); }
chk()  { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }

echo "== 1. Manifest агента"
M=.github/agents/build-engineer.agent.md
chk "manifest існує"                         "test -f $M"
chk "manifest містить роль"                  "grep -q '^# Роль' $M"
chk "manifest містить заборонені дії"        "grep -q '^# Заборонені дії' $M"
chk "manifest містить критерії завершення"   "grep -q '^# Критерії успішного завершення' $M"

echo "== 2. Skills"
for s in project-scaffold build-and-test github-actions; do
  f=.github/skills/$s/SKILL.md
  chk "skill $s існує"                        "test -f $f"
  for sec in 'Призначення' 'Входи' 'Виходи' 'Перевірки' 'Типові помилки'; do
    chk "skill $s: розділ «${sec}»"             "grep -q '^## $sec' $f"
  done
done

echo "== 3. Commands"
for c in git-init create-project create-build create-actions check init; do
  chk "command $c існує"                      "test -f .github/prompts/$c.prompt.md"
done
order=$(grep -E '^[0-9]\. `' .github/prompts/init.prompt.md | sed -E 's/^[0-9]\. `([a-z-]+)`.*/\1/' | tr '\n' ' ')
[ "$order" = "git-init create-project create-build create-actions check " ] \
  && ok "init викликає команди в правильному порядку" || bad "порядок команд у init: «${order}»"

echo "== 4. Проєкт, складання, тести"
for f in CMakeLists.txt src/main.cpp src/mathlib.cpp include/mathlib.hpp tests/test_basic.cpp ci.sh ci.bat README.md .gitignore; do
  chk "файл $f існує" "test -f $f"
done
if bash ci.sh > build_check.log 2>&1; then ok "ci.sh: складання і тести пройшли"; else bad "ci.sh завершився з помилкою (див. build_check.log)"; tail -n 20 build_check.log; fi
chk "виконуваний файл hello створено"        "test -x build/hello || test -f build/Release/hello.exe"
chk "тест BasicAddition пройшов"             "grep -q 'BasicAddition' build_check.log && grep -q '100% tests passed' build_check.log"
rm -f build_check.log

echo "== 5. GitHub Actions"
Y=.github/workflows/ci.yml
chk "ci.yml існує"                           "test -f $Y"
chk "YAML валідний"                          "python3 -c \"import yaml; yaml.safe_load(open('$Y'))\""
for os in ubuntu-latest windows-latest; do chk "workflow містить $os" "grep -q '$os' $Y"; done
chk "workflow містить macOS (macos-latest або macos-NN)" "grep -Eq 'macos-(latest|[0-9]+)' $Y"
chk "workflow викликає ci.sh та ci.bat"      "grep -q 'ci.sh' $Y && grep -q 'ci.bat' $Y"
chk "у workflow немає secrets"               "! grep -qi 'secrets\\.' $Y"

echo "== 6. Git"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  chk "build/ ігнорується Git"               "git check-ignore -q build/"
  chk "build/ не відстежується"              "test -z \"\$(git ls-files build)\""
  chk "у відстежуваних файлах немає секретів" "! git grep -nIE '(ghp_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN (RSA|OPENSSH|PRIVATE) )' -- ."
else
  bad "каталог не є Git-репозиторієм"
fi

total=$((pass+fail))
echo
if [ "$fail" -eq 0 ]; then echo "RESULT: PASS ($pass/$total)"; exit 0; else echo "RESULT: FAIL ($pass/$total passed, $fail failed)"; exit 1; fi
