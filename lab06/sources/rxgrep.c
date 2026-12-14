#include "regex-util.h"
#include <locale.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int print_groups(const char *line, const regmatch_t *matches, size_t count)
{
    for (size_t group = 1; group < count; ++group) {
        regoff_t start = matches[group].rm_so;
        regoff_t end = matches[group].rm_eo;
        if (printf("%zu\t%d\t%d\t", group, (int)start, (int)end) < 0)
            return -1;
        if (start >= 0 &&
            fwrite(line + start, 1, (size_t)(end - start), stdout) != (size_t)(end - start))
            return -1;
        if (putchar('\n') == EOF)
            return -1;
    }
    return 0;
}

int main(int argc, char **argv)
{
    setlocale(LC_ALL, "");
    int groups = argc == 3 && strcmp(argv[1], "--groups") == 0;
    if (argc != 2 && !groups) {
        fprintf(stderr, "Usage: %s [--groups] ERE\n", argv[0]);
        return 2;
    }
    regex_t regex;
    int error = regcomp(&regex, argv[argc - 1], REG_EXTENDED);
    if (error != 0) {
        regex_error(error, &regex);
        return 2;
    }

    size_t count = groups ? regex.re_nsub + 1 : 0;
    regmatch_t *matches = count ? calloc(count, sizeof(*matches)) : NULL;
    if (count && matches == NULL) {
        perror("calloc");
        regfree(&regex);
        return 2;
    }

    int result = 1;
    char *line = NULL;
    size_t capacity = 0;
    ssize_t length;
    while ((length = getline(&line, &capacity, stdin)) >= 0) {
        if (memchr(line, '\0', (size_t)length) != NULL) {
            fputs("Input must be text without NUL bytes\n", stderr);
            result = 2;
            break;
        }
        if (length && line[length - 1] == '\n')
            line[--length] = '\0';
        error = regexec(&regex, line, count, matches, 0);
        if (error == 0) {
            if (puts(line) == EOF || (groups && print_groups(line, matches, count) < 0)) {
                result = 2;
                break;
            }
            result = 0;
        } else if (error != REG_NOMATCH) {
            regex_error(error, &regex);
            result = 2;
            break;
        }
#ifndef LAB06_LEAK_EXPERIMENT
        free(line);
#endif
        line = NULL;
        capacity = 0;
    }
    if (ferror(stdin) || !feof(stdin) || fflush(stdout) == EOF)
        result = 2;
    free(line);
    free(matches);
    regfree(&regex);
    return result;
}
