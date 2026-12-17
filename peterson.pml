/* Алгоритм Петерсона, 2 процесса.
 * Варианты модели: WAIT_EARLY, BLOCKING_WAIT, BUG_NOCHECK, BUG_NOTURN, BUG_ALT. */

bool flag[2];
byte turn;
bool req[2];
bool waiting[2];
bool incrit[2];
byte nin;
byte ot[2];

/* Ожидание: цикл опроса (как while в коде); с BLOCKING_WAIT - один блокирующий guard */
#ifdef BLOCKING_WAIT
#define WAIT(c) (c)
#else
#define WAIT(c) do :: (c) -> break :: else -> tick = 1 - tick od
#endif

proctype P(byte i)
{
    byte j = 1 - i;
    bit tick = 0;

    do
    :: tick = 1 - tick
    :: atomic { flag[i] = true; req[i] = true };
#ifdef WAIT_EARLY
       waiting[i] = true;
#endif
#ifndef BUG_ALT
       turn = j;
#endif
#ifndef WAIT_EARLY
       waiting[i] = true;
#endif

#if defined(BUG_NOCHECK)
       skip;
#elif defined(BUG_ALT)
       WAIT(turn == i);
#elif defined(BUG_NOTURN)
       WAIT(!flag[j]);
#else
       WAIT(!flag[j] || turn == i);
#endif

       atomic {
           waiting[i] = false;
           req[i]     = false;
           incrit[i]  = true;
           nin++;
           if
           :: waiting[j] && ot[j] < 3 -> ot[j]++
           :: else -> skip
           fi;
           ot[i] = 0
       }
       assert(nin == 1);

       atomic { incrit[i] = false; nin-- }
#ifdef BUG_ALT
       turn = j;
#endif
       flag[i] = false
    od
}

init { atomic { run P(0); run P(1) } }

ltl s1_mutex      { [] !(incrit[0] && incrit[1]) }
ltl s2_flag       { [] ((incrit[0] -> flag[0]) && (incrit[1] -> flag[1])) }
ltl s3_overtake   { [] (ot[0] <= 1 && ot[1] <= 1) }

ltl l1_nostarv0   { [] (req[0] -> <> incrit[0]) }
ltl l2_nostarv1   { [] (req[1] -> <> incrit[1]) }
ltl l3_progress   { [] ((waiting[0] || waiting[1]) -> <> (incrit[0] || incrit[1])) }

ltl x1_flagbug    { [] (flag[0] -> <> incrit[0]) }
