# ЛР7: требования и план доказательств

Методичка: task/LR7.pdf, 11 страниц, прочитана полностью 11.12.2026 (МСК).
Исходники предыдущих ЛР не требуются: работа независимая (с. 3).
Стенд: только rdsu-alt, ALT p11/x86_64. Сборку и проверки выполняем в ВМ.
Состояние при старте: 4 CPU, 7,8 ГиБ RAM, 11 ГиБ свободно на / вместо
требуемых 30 ГБ. Место не освобождаем удалением сохранённых материалов.

| Пункт | Обязательный опыт | Проверка результата | Журнал | Скриншот (план) |
|---|---|---|---|---|
| 1.1 | Свежий клон dev, структура lab07 | HEAD, status, каталоги | 01-prepare.log, 00-platform.log | 00-platform |
| 1.2 | true и ls; stdout/stderr отдельно | Число вызовов, протокол в stderr | task01/* | 01-streams |
| 1.3 | strace -c | Обращения, ошибки, время, три лидера | task01/stats | 02-statistics |
| 1.4 | Фильтры file, openat, путь, успех | Монотонное уменьшение строк | task01/filter-counts | 03-filters |
| 1.5 | -y и -s; библиотеки и локали | Числовые FD против путей, длинные строки | task01/fd-* | 04-descriptors |
| 1.6 | -v, полное окружение | Собственная переменная в execve, источник env | task01/environment | 05-environment |
| 2.1–2.4 | Потомки, execve, PID, слитные ключи | Объём >=2x, число execve, PID у всех строк | task02/* | 06-children |
| 2.5 | Стек -k, debug и stripped | Имена функций, фактическое поведение без debug | task02/stack-* | 07-stack |
| 2.6 | SIGCHLD | Сигнал родителю от завершившегося потомка | task02/follow | 06-children |
| 3.1–3.2 | strace/ltrace одной программы | >=2 функции с syscall и >=2 без него | task03/* | 08-levels |
| 3.3 | Статическая сборка и ltrace | ELF static, нет библиотечных вызовов | task03/static* | 09-static |
| 3.4 | ftrace, обзор systemtap | available_tracers, назначение | 03-root-prepare.log | 10-kernel |
| 3.5 | strace и gdb attach к чужому процессу | Оба отказа, Yama=1 | task03/attach* | 11-yama |
| 4.1–4.4 | rand, shared override, nm, 3 запуска, ldd | U/T, фиксированное значение, порядок DSO | task04/* | 12-preload |
| 4.5–4.6 | Приоритет символов и угроза | Объяснение LD_PRELOAD и /etc/ld.so.preload | README.md | 12-preload |
| 5.1–5.4 | Перенос файла с полной проверкой | Таблица >=6 ситуаций, сохранность, cmp | task05/*, check/move.tsv | 13-move |
| 5.5 | args, ENOENT, EACCES source/directory | Коды, strerror, файлы | task05/* | 14-permissions |
| 6.1–6.2 | Ошибка read и сдвиг счётчика загрузчика | Счётчик read до main, эталон | task06/* | 15-inject-read |
| 6.3 | >=3 syscall с ошибками | Коды и сохранность source/destination | task06/* | 16-inject-errors |
| 6.4 | retval, signal, when=N и N+ | Различие одного/всех вызовов | task06/* | 17-inject-modes |
| 6.5 | unlink override с подстрокой | Защищённый сохранён, обычный удалён | task06/preload-* | 18-unlink |
| 6.6 | make test-move, порча эталона | Успех, ожидаемый FAIL, восстановление | task06/suite-* | 19-move-suite |
| 7.1 | Операции с файлами, SIGUSR1/SIGUSR2 | Информация и выход по числу сигналов | task07/* | 20-signals |
| 7.2–7.4 | >=4 теста, авария без handler | Сверка файла + маркер killed из strace | task07/* | 21-package-tests |
| 7.5–7.6 | spec %check, gear/Hasher, отдельный git | Полный журнал %check и тестов | package/* | 22-hasher |
| 7, отриц. | Порча эталона в RPM | Отказ сборки, восстановление и успех | package/* | 23-bad-reference |
| 7, завис. | Убрать BuildRequires: strace | Отказ чистой сборки, восстановление и успех | package/* | 24-dependency |
| 8.1–8.3 | check-lab07.sh, bash -n | PASS/FAIL/SKIP, ненулевой при FAIL | check/* | 25-check |
| 8.4–8.5 | README, публикация двух repo, lab07 | Состав, аннотированный тег, refs | publication/* | 26-publication |
| 8.6 | Клоны с GitHub, порча/восстановление | PASS→FAIL→PASS, чистое дерево | github-verification/* | 27-github |
| 5 | Контрольные вопросы 1–10 | Ответы с фактами опытов | REPORT.md | — |

Отчёт оформляется после опытов и сверки этой таблицы. ФИО преподавателя
пока отсутствует; прежнее согласованное обозначение — «ФИО уточняется».
