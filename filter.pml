/* Filter lock: обобщение Петерсона на NPROC процессов (spin -DNPROC=3 -a filter.pml) */
#ifndef NPROC
#define NPROC 3
#endif

byte level[NPROC];
byte victim[NPROC];
bool incrit[NPROC];
byte nin;

proctype P(byte i)
{
    byte l, k;
    bool ok, pass;
    bit tick = 0;

    do
    :: tick = 1 - tick               /* простой */
    :: l = 1;
       do
       :: l < NPROC ->
          level[i] = l;
          victim[l] = i;
          pass = false;
          do
          :: pass -> break
          :: else ->
             atomic {                /* один опрос условия ожидания */
                 ok = true; k = 0;
                 do
                 :: k < NPROC ->
                    if
                    :: k != i && level[k] >= l -> ok = false
                    :: else -> skip
                    fi;
                    k++
                 :: else -> break
                 od;
                 if
                 :: ok || victim[l] != i -> pass = true
                 :: else -> skip
                 fi
             }
          od;
          l++
       :: else -> break
       od;

       atomic { incrit[i] = true; nin++ }
       assert(nin == 1);
       atomic { incrit[i] = false; nin--; level[i] = 0 }
    od
}

init { atomic { byte x = 0; do :: x < NPROC -> run P(x); x++ :: else -> break od } }

ltl mutex    { [] (nin <= 1) }
ltl nostarv0 { [] (level[0] > 0 -> <> incrit[0]) }
