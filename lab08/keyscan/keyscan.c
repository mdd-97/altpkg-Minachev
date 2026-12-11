#ifdef HAVE_CONFIG_H
#include "config.h"
#endif
#include <ncurses.h>
#include <unistd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifndef WINDOW_MARGIN
#define WINDOW_MARGIN 2
#endif
#ifndef PACKAGE_STRING
#define PACKAGE_STRING "keyscan manual"
#define PACKAGE_BUGREPORT "https://github.com/mdd-97/altpkg-Minachev/issues"
#endif
int main(void) {
    if (!isatty(STDIN_FILENO)) {
        fputs("keyscan: stdin is not a terminal\n", stderr);
        return 2;
    }
    if (!initscr()) return 3;
    cbreak(); noecho();
    int rows, cols;
    getmaxyx(stdscr, rows, cols);
    if (WINDOW_MARGIN < 0 || cols <= 2 * WINDOW_MARGIN + 20 || rows < 8) {
        endwin(); fputs("keyscan: terminal is too small\n", stderr); return 4;
    }
    WINDOW *w = newwin(rows - 2, cols - 2 * WINDOW_MARGIN, 1, WINDOW_MARGIN);
    if (!w) { endwin(); return 3; }
#ifdef ENABLE_KEYPAD
    keypad(w, TRUE);
#endif
    box(w, 0, 0);
    mvwprintw(w, 1, 2, "%s", PACKAGE_STRING);
    mvwprintw(w, 2, 2, "%s", PACKAGE_BUGREPORT);
    mvwprintw(w, 3, 2, "margin=%d keypad=%s; ESC exits", WINDOW_MARGIN,
#ifdef ENABLE_KEYPAD
               "yes"
#else
               "no"
#endif
    );
    wrefresh(w);
    int key;
    while ((key = wgetch(w)) != ERR) {
        const char *name = keyname(key);
        mvwprintw(w, 5, 2, "code=%d name=%s                    ", key, name ? name : "unknown");
        wrefresh(w);
        if (key == 27) break;
    }
    delwin(w); endwin();
    return 0;
}
