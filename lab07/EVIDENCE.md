# ЛР7: таблица фактических доказательств

11.12.2026 (МСК). Работа не завершена. План всех обязательных подпунктов — REQUIREMENTS.md. Ниже зафиксированы уже выполненные опыты; пустые этапы не считаются выполненными.

| Пункт методички → опыт | Журнал и код возврата | Скриншот | Вывод |
|---|---|---|---|
| 1.1 → свежий клон dev от 8899bd5, стенд | 01-prepare.log, 00-platform.log; 0 | 00-platform.png | rdsu-alt, p11/x86_64; свободного места меньше требования |
| 1.2 → true/ls, раздельные stdout/stderr | task01/true.*, ls.*, summary, streams-separate.log, only-stdout, only-stderr; 0 | 01-streams.png, 01-streams-separate.png | 3/0 и 162/15 строк; протокол в stderr |
| 1.3 → strace -c | task01/stats; 0 | 02-statistics.png | 161 вызов, 22 ошибки; mmap 39, openat 35, close 23 |
| 1.4 → последовательные фильтры | task01/{full,file,openat,path,success}, summary; 0 | 03-filters.png | 163→64→36→3→2 строки |
| 1.5 → пути FD, строковый предел | task01/fd-numeric, fd-path; 0 | 04-descriptors.png, 04-locales.png | Библиотеки/локали видны у FD; 8 против 256 байт строк |
| 1.6 → полное контролируемое окружение | task01/environment; 0 | 05-environment.png | В execve видны все три переменные, включая MARKER |
| 2.1–2.4, 2.6 → потомки, PID, execve, SIGCHLD | task02/no-follow, follow, exec, separate-options, summary; 0 | 06-children.png | 208/749 строк, 17554/66331 байт, все 749 с PID; 9 запусков |
| 2.5 → стек debug/strip, дополнительно -kk | task02/stack-debug*, stack-stripped*, *sections; 0 | 07-stack.png | Имена demo/main есть только до strip; отдельного сообщения о debug нет — расхождение с формулировкой методички |
| 3.1–3.2 → один levels через strace/ltrace | task03/syscalls, library-final; 0 | 08-levels.png | open/write дают syscall; strlen/atoi выполняются без него |
| 3.3 → статический levels | task03/build-static, static-file, static-library, static-stderr; сборка 0, ltrace 1 | 08-levels.png | ELF static; ltrace не находит .dynsym/.dynstr, библиотечных событий нет |
| 3.4 → список ftrace | 03-root-tracers.log; ROOT_TRACERS_PASS, 19:44 МСК | 10-kernel.png | Получены blk, function_graph, function, nop; Yama=1 |
| 3.5 → strace/GDB attach к чужому процессу | task03/attach.log; 1/1 | 11-yama.png | Оба отказа Operation not permitted, Yama=1; настройка не менялась |
| 4.1–4.6 → rand, nm, 3 запуска, ldd, LD_DEBUG | task04/*; 0 | 12-preload.png, 12-preload-runs.png | U/T; fixed-rand до libc, три одинаковых эталонных вывода; обычные различаются |
| 5.1–5.5 → перенос, обычные ошибки и сохранность | task06-final/suite.log, build.log; 0 | 13-move.png | Коды 0,2,3,4; байты проверены; недоступный target не создан |
| 6.1–6.3 → EIO read, ENOSPC write, EIO close, EACCES unlink | task06-final/*.strace, suite.log; код suite 0, коды программы 5/6/7/8/9 | 13-move.png, 15-inject-read.png | Первый read выполняет загрузчик; read=2 — данные программы; исходник сохраняется |
| 6.4 → retval, when=2 и 2+, signal | task06/once*, onwards*, sequence-signals.*; 0 | 17-inject-modes.png, 21-package-tests.png | Подменён 1 или 3 getpid; сигнал продемонстрирован отдельно |
| 6.5 → KEEP unlink override | task06-final/suite.log, check-final-before-admin.log; 0 | 13-move.png | KEEP сохранён, ordinary удалён, копии совпали |
| 6.6 → test-move, порча/восстановление | task06-final/bad-reference.log, restored.log, negative-summary; make 2→0 | 19-move-suite.png | Отрицательный опыт ожидаемый, восстановление подтверждено |
| 7.1–7.4 → четыре теста sequence, сигналы и авария | sequence-initial.log, task06/sequence-*.{strace,output}; suite 0 | 21-package-tests.png | normal 0, read-error 20, signals 0, handler-error -12; маркер SIGUSR2 взят из трассы |
| 7.5–7.6 → отдельный git, spec, gear-hsh %check | package-build-initial.log; 0 | 22-hasher.png | Первая сборка, восстановление и финальный состав d59d00d прошли четыре теста; package-final.log: 0 |
| 7 → порча эталона RPM | package-bad-reference.log; 1 | 23-bad-reference.png | FAIL normal и отказ %check подтверждены |
| 7 → восстановление эталона RPM | package-restored-proxy.log; 0. До него транспортные отказы 1/100 сохранены отдельно | 22-hasher.png, 23-bad-reference.png | Все четыре теста прошли; сетевые отказы не засчитаны |
| 7 → убрать/вернуть BuildRequires strace | package-no-strace-retry.log: 1, package-dependency-restored.log: 0, PACKAGE_NEGATIVE_PASS | 24-dependency.png | Причина отказа — FileNotFoundError для strace; восстановление подтверждено |
| 8.1–8.3 → общий сценарий и bash -n | syntax.log: 0; check-final.log: 13/0/0, код 0 | 25-check.png | ADMIN и ISOLATED читают подтверждённые протоколы (RECORDED), остальные группы LIVE |
| 8.4–8.6 → публикация, lab07, свежие клоны, порча/восстановление | Пакет main/d59d00d опубликован Дамиром; основной репозиторий и свежие клоны проверяются после первого коммита | Кадр приёмки будет в локальном комплекте | Успех приёмки пока не приписывается |

## Ограничения и дальнейшая проверка

- Скриншоты находятся в локальном комплекте на Mac: lab07-screenshots; имена в таблице не означают, что PNG опубликованы в Git.
- Свободное место на старте 11 ГиБ вместо требуемых 30 ГБ; это несоответствие окружения, а не подтверждение требования.
- Инструменты ltrace, static glibc и errno извлечены из официальных RPM p11 в /home/user/rdsu-lab07/tools. Установленные пакеты ОС не менялись. Полные версии и SHA-256 RPM — 22-user-tools.log.
- В версии ltrace 0.7.91 строковые аргументы в данном протоколе отображены как первый символ. Названия функций и возвращаемые значения сохранены без редактирования; вывод нельзя выдавать за полное декодирование строк.
- Сборка с испорченным эталоном провалилась именно в %check. Два транспортных отказа и ошибка отсутствовавшего рабочего каталога отдельно сохранены; они не засчитаны. Затем успешное восстановление и настоящий отказ без strace получены. Окончательный самостоятельный пакет после удаления неиспользуемых программ собран успешно: package-final.log, FINAL_PACKAGE_PASS; sequence и тесты не изменились по SHA-256.
- Отчёт DOCX/PDF и ZIP хранятся на Mac. Их оформление и локальная визуальная проверка отделены от публикации исходников.

Окончательный move после отказа unlink source удаляет dest (код 9, source сохранён). Первоначальный вариант с dest=1 сохранён в baseline и ранних журналах; актуальные доказательства — только task06-final. Три затронутых кадра заменены и повторно просмотрены.

Финальный пакетный git: main/d59d00d2d7321fcbcf8e733c0ff7fa36f404ec1a, дерево чистое. Mac: /Users/dm/rdsu-work/lab07-package. Общий прогон после исправления move: 12 PASS, 0 FAIL, 1 SKIP, код 0; после root-опыта получен окончательный итог 13/0/0, код 0 (check-final.log). Окончательные исходники и тесты на Mac совпали по SHA-256 с ВМ (logs/source-checksums-final.log).
