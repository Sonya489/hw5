| Запуск | Вариант модели | Свойство | Флаги pan | Результат | Состояний | Глубина | Память под состояния, МБ | Память всего, МБ | Время, с | Операторов в трассе |
|---|---|---|---|---|---|---|---|---|---|---|
| P01 | Peterson | s1_mutex | `-a` | pass | 441 | 506 | 0.287 | 128.730 | 0.06 | - |
| P02 | Peterson | s2_flag | `-a` | pass | 441 | 506 | 0.287 | 128.730 | 0.06 | - |
| P03 | Peterson | s3_overtake | `-a` | pass | 441 | 506 | 0.287 | 128.730 | 0.04 | - |
| P04 | Peterson | l1_nostarv0 | `-a -f` | pass | 750 | 506 | 0.287 | 128.730 | 0.05 | - |
| P05 | Peterson | l2_nostarv1 | `-a -f` | pass | 751 | 508 | 0.287 | 128.730 | 0.05 | - |
| P06 | Peterson | l3_progress | `-a -f` | pass | 718 | 506 | 0.287 | 128.730 | 0.05 | - |
| P07 | Peterson (assert + deadlock) | NOLTL | `` | pass | 441 | 268 | 0.289 | 128.730 | 0.05 | - |
| P08 | Peterson, без fairness | l1_nostarv0 | `-a` | fail | 24 | 52 | 0.287 | 128.730 | 0.05 | 46 |
| P09 | Peterson, без fairness | l2_nostarv1 | `-a` | fail | 10 | 19 | 0.287 | 128.730 | 0.05 | 14 |
| P10 | Peterson, без fairness | l3_progress | `-a` | fail | 10 | 19 | 0.287 | 128.730 | 0.05 | 14 |
| P11 | Peterson, BLOCKING_WAIT | l1_nostarv0 | `-a -f` | pass | 521 | 324 | 0.288 | 128.730 | 0.05 | - |
| P12 | Peterson, BLOCKING_WAIT | l3_progress | `-a -f` | pass | 473 | 324 | 0.288 | 128.730 | 0.05 | - |
| M01 | WAIT_EARLY | s3_overtake | `-a -i` | fail | 555 | 330 | 0.820 | 128.730 | 0.07 | 38 |
| M02 | WAIT_EARLY | s1_mutex | `-a` | pass | 704 | 613 | 0.287 | 128.730 | 0.05 | - |
| M03 | BUG_NOCHECK | s1_mutex | `-a -i` | fail | 301 | 190 | 0.821 | 128.730 | 0.06 | 30 |
| M04 | BUG_NOCHECK (assert) | NOLTL | `-i` | fail | 311 | 104 | 0.823 | 128.730 | 0.06 | 30 |
| M05 | BUG_NOTURN+BLOCKING (deadlock) | NOLTL | `-i` | fail | 180 | 33 | 0.823 | 128.730 | 0.05 | 13 |
| M06 | BUG_NOTURN (livelock) | l3_progress | `-a -f` | fail | 49 | 110 | 0.287 | 128.730 | 0.05 | 54 |
| M07 | BUG_NOTURN | s1_mutex | `-a` | pass | 418 | 313 | 0.287 | 128.730 | 0.05 | - |
| M08 | BUG_ALT | s1_mutex | `-a` | pass | 477 | 557 | 0.287 | 128.730 | 0.05 | - |
| M09 | BUG_ALT | l1_nostarv0 | `-a -f` | fail | 582 | 553 | 0.287 | 128.730 | 0.05 | 402 |
| M10 | WAIT_EARLY, без -i | s3_overtake | `-a` | fail | 242 | 330 | 0.287 | 128.730 | 0.05 | 230 |
| M11 | BUG_NOCHECK, без -i | s1_mutex | `-a` | fail | 87 | 190 | 0.288 | 128.730 | 0.05 | 169 |
| M12 | BUG_NOCHECK (assert), без -i | NOLTL | `` | fail | 87 | 104 | 0.289 | 128.730 | 0.05 | 169 |
| M13 | BUG_NOTURN+BLOCKING, без -i | NOLTL | `` | fail | 29 | 33 | 0.289 | 128.730 | 0.05 | 50 |
| P13 | Peterson, формула с flag (ошибка спецификации) | x1_flagbug | `-a -f` | fail | 355 | 321 | 0.287 | 128.730 | 0.05 | 241 |
