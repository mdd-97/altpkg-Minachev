# rdsu-keyscan-Minachev

ЛР8 РДСУ: адаптация к окружению при сборке. Программа показывает код и имя клавиши в окне ncurses. Escape завершает работу. Без терминала на stdin выдаётся сообщение `keyscan: stdin is not a terminal`, код возврата 2.

Стенд: ALT p11, x86_64. Сборочные зависимости: gcc, make, autoconf, automake, libncurses-devel. Для сборки непосредственно из Git нужны Gear и Hasher с зарегистрированным пользователем.

```sh
autoreconf -fisv
mkdir build
cd build
../configure --enable-keypad --with-margin=2
make
make check
```

`--disable-keypad` отключает распознавание последовательностей функциональных клавиш. Тогда первый ESC в последовательности F1 завершает программу. `--with-margin=N` задаёт горизонтальный отступ окна. `config.h`, `configure`, `Makefile.in` и другие порождённые файлы в Git не хранятся.

Для RPM используется один spec с `%def_enable keypad` и `%subst_enable keypad`:

```sh
gear-hsh --workdir="$HOME/hasher-keyscan"
gear-hsh --workdir="$HOME/hasher-keyscan" --rpmbuild-args="--disable keypad"
```

Рабочий каталог предварительно создаётся. Оба варианта имеют одинаковые имя и версию: перед второй сборкой первый RPM нужно сохранить отдельно. Для замены уже установленного варианта той же версии требуется переустановка с `--replacepkgs` внутри изолированного окружения.

В `%check` вызывается `make check`: тест сверяет код 2, пустой stdout и точную диагностику отказа при вводе из `/dev/null`. Порча `notty.expected` должна вызвать FAIL и ненулевой результат `make check`; после восстановления тест проходит.

Основной отчёт, сценарий PTY-проверки F1, изолированные опыты и фактические журналы: [altpkg-Minachev, lab08](https://github.com/mdd-97/altpkg-Minachev/tree/dev/lab08). DOCX и архив сдачи хранятся отдельно на Mac.

Успех локальной сборки не означает приёмку преподавателем или полное соответствие правилам Sisyphus. В пользовательском Hasher остаются локальные исключения проверок gpg, packager и changelog.
