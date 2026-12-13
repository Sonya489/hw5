#!/usr/bin/env bash
# Запуск всех проверок Spin. ./run_all.sh [all|peterson|filter]; результаты в logs/
set -u
cd "$(dirname "$0")"
WHAT="${1:-all}"
mkdir -p logs build
TIMEOUT="${TIMEOUT:-300}"

# check ID MODEL SPIN_DEFS GCC_DEFS PROP|NOLTL PAN_FLAGS EXPECT(pass|fail) SUMMARY DESC
# NOLTL = без LTL: проверяются assert и deadlock
check() {
  local id="$1" model="$2" sdefs="$3" gdefs="$4" prop="$5" pflags="$6" expect="$7" sumf="$8" desc="$9"
  local dir="build/$id"
  rm -rf "$dir"; mkdir -p "$dir"
  grep -v '^ltl ' "$model" > "$dir/m.pml"
  if [ "$prop" != "NOLTL" ]; then grep "^ltl $prop " "$model" >> "$dir/m.pml"; fi
  ( cd "$dir" && spin $sdefs -a m.pml > spin_gen.log 2>&1 && gcc -O2 -w $gdefs -o pan pan.c > gcc.log 2>&1 )
  local t0 t1 dt
  t0=$(date +%s.%N)
  ( cd "$dir" && timeout "$TIMEOUT" ./pan $pflags ) > "logs/$id.log" 2>&1
  t1=$(date +%s.%N)
  dt=$(awk -v a="$t0" -v b="$t1" 'BEGIN{printf "%.2f", b-a}')

  local errs states trans depth mem res mark=""
  errs=$(grep -oE 'errors: [0-9]+' "logs/$id.log" | head -1 | awk '{print $2}')
  states=$(grep -E 'states, stored' "logs/$id.log" | head -1 | awk '{print $1}')
  trans=$(grep -E 'transitions \(= stored\+matched\)' "logs/$id.log" | head -1 | awk '{print $1}')
  depth=$(grep -oE 'depth reached [0-9]+' "logs/$id.log" | head -1 | awk '{print $3}')
  mem=$(grep -E 'total actual memory usage' "logs/$id.log" | head -1 | awk '{print $1}')
  [ -z "$mem" ] && mem=$(grep -E 'memory used for hash array' "logs/$id.log" | head -1 | awk '{print $1}')
  smem=$(grep -E 'actual memory usage for states' "logs/$id.log" | head -1 | awk '{print $1}')
  if [ -z "${errs:-}" ]; then res="timeout"
  elif grep -q 'max search depth too small' "logs/$id.log"; then res="incomplete"   # обход оборван по глубине - вердикта нет
  elif [ "$errs" = "0" ]; then res="pass"; else res="fail"; fi
  if [ "$res" != "$expect" ]; then mark=" !!"; fi

  local steps="-"
  if [ "$res" = "fail" ] && ls "$dir"/m.pml*.trail >/dev/null 2>&1; then
    ( cd "$dir" && spin -t -p -g -l $sdefs m.pml ) > "logs/trace_$id.txt" 2>&1
    steps=$(grep -cE '^ *[0-9]+:\s+proc' "logs/trace_$id.txt")
  fi
  printf '| %s | %s | %s | `%s` | %s%s | %s | %s | %s | %s | %s | %s |\n' \
    "$id" "$desc" "$prop" "$pflags" "$res" "$mark" "${states:--}" "${depth:--}" "${smem:--}" "${mem:--}" "$dt" "$steps" >> "$sumf"
  echo "[$id] $desc / $prop / pan $pflags -> $res$mark (states=${states:--}, ${dt}s)"
}

header() {
  printf '| Запуск | Вариант модели | Свойство | Флаги pan | Результат | Состояний | Глубина | Память под состояния, МБ | Память всего, МБ | Время, с | Операторов в трассе |\n' > "$1"
  printf '|---|---|---|---|---|---|---|---|---|---|---|\n' >> "$1"
}

if [ "$WHAT" = "all" ] || [ "$WHAT" = "peterson" ]; then
  S=logs/summary_peterson.md; header "$S"
  M=peterson.pml
  # --- корректный алгоритм ---
  check P01 $M "" "" s1_mutex    "-a"    pass $S "Peterson"
  check P02 $M "" "" s2_flag     "-a"    pass $S "Peterson"
  check P03 $M "" "" s3_overtake "-a"    pass $S "Peterson"
  check P04 $M "" "" l1_nostarv0 "-a -f" pass $S "Peterson"
  check P05 $M "" "" l2_nostarv1 "-a -f" pass $S "Peterson"
  check P06 $M "" "" l3_progress "-a -f" pass $S "Peterson"
  check P07 $M "" "" NOLTL       ""      pass $S "Peterson (assert + deadlock)"
  # --- без fairness ---
  check P08 $M "" "" l1_nostarv0 "-a"    fail $S "Peterson, без fairness"
  check P09 $M "" "" l2_nostarv1 "-a"    fail $S "Peterson, без fairness"
  check P10 $M "" "" l3_progress "-a"    fail $S "Peterson, без fairness"
  # --- блокирующий guard ---
  check P11 $M "-DBLOCKING_WAIT" "" l1_nostarv0 "-a -f" pass $S "Peterson, BLOCKING_WAIT"
  check P12 $M "-DBLOCKING_WAIT" "" l3_progress "-a -f" pass $S "Peterson, BLOCKING_WAIT"
  # --- Мутанты ---
  check M01 $M "-DWAIT_EARLY" "-DREACH" s3_overtake "-a -i" fail $S "WAIT_EARLY"
  check M02 $M "-DWAIT_EARLY" "" s1_mutex    "-a"    pass $S "WAIT_EARLY"
  check M03 $M "-DBUG_NOCHECK" "-DREACH" s1_mutex "-a -i" fail $S "BUG_NOCHECK"
  check M04 $M "-DBUG_NOCHECK" "-DREACH" NOLTL "-i" fail $S "BUG_NOCHECK (assert)"
  check M05 $M "-DBUG_NOTURN -DBLOCKING_WAIT" "-DREACH" NOLTL "-i" fail $S "BUG_NOTURN+BLOCKING (deadlock)"
  check M06 $M "-DBUG_NOTURN" "" l3_progress "-a -f" fail $S "BUG_NOTURN (livelock)"
  check M07 $M "-DBUG_NOTURN" "" s1_mutex    "-a"    pass $S "BUG_NOTURN"
  check M08 $M "-DBUG_ALT" "" s1_mutex       "-a"    pass $S "BUG_ALT"
  check M09 $M "-DBUG_ALT" "" l1_nostarv0    "-a -f" fail $S "BUG_ALT"
  # --- без -i (для сравнения длины трасс) ---
  check M10 $M "-DWAIT_EARLY" "" s3_overtake "-a"    fail $S "WAIT_EARLY, без -i"
  check M11 $M "-DBUG_NOCHECK" "" s1_mutex   "-a"    fail $S "BUG_NOCHECK, без -i"
  check M12 $M "-DBUG_NOCHECK" "" NOLTL      ""      fail $S "BUG_NOCHECK (assert), без -i"
  check M13 $M "-DBUG_NOTURN -DBLOCKING_WAIT" "" NOLTL "" fail $S "BUG_NOTURN+BLOCKING, без -i"
  # --- ошибочная формула ---
  check P13 $M "" "" x1_flagbug "-a -f" fail $S "Peterson, формула с flag (ошибка спецификации)"
  echo; cat "$S"
fi

if [ "$WHAT" = "all" ] || [ "$WHAT" = "filter" ]; then
  S=logs/summary_filter.md; header "$S"
  M=filter.pml
  for n in 2 3 4; do
    D="-DNPROC=$n"
    exp=pass; [ "$n" = "4" ] && exp=incomplete   # N=4 не помещается в лимит глубины
    check F${n}a $M "$D" "" mutex "-a -m2000000" $exp $S "N=$n POR (по умолч.)"
    check F${n}b $M "$D" "-DNOREDUCE" mutex "-a -m2000000" $exp $S "N=$n без POR"
    check F${n}c $M "$D" "-DBITSTATE" mutex "-a -m2000000" $exp $S "N=$n bitstate"
    check F${n}d $M "$D" "-DCOLLAPSE" mutex "-a -m2000000" $exp $S "N=$n COLLAPSE"
  done
  for n in 2 3; do
    D="-DNPROC=$n"
    check G${n}a $M "$D" "" nostarv0 "-a -f -m2000000" pass $S "N=$n POR (по умолч.)"
    check G${n}b $M "$D" "-DNOREDUCE" nostarv0 "-a -f -m2000000" pass $S "N=$n без POR"
  done
  echo; cat "$S"
fi
