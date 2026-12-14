#include "regex-util.h"
#include <locale.h>
#include <stdio.h>
#include <string.h>

static int write_range(const char *line, size_t start, size_t end)
{
    return fwrite(line + start, 1, end - start, stdout) == end - start ? 0 : -1;
}

static int validate(const char *replacement, size_t groups)
{
    for (const char *p = replacement; *p; ++p) {
        if (*p != '\\')
            continue;
        ++p;
        if (*p >= '1' && *p <= '9') {
            if ((size_t)(*p - '0') > groups) {
                fprintf(stderr, "No capture group %c\n", *p);
                return -1;
            }
        } else if (*p != '\\' && *p != '&') {
            fputs("Invalid escape in replacement\n", stderr);
            return -1;
        }
    }
    return 0;
}

static int substitute(const char *line, const char *replacement, const regmatch_t *matches)
{
    if (write_range(line, 0, (size_t)matches[0].rm_so) < 0)
        return -1;
    for (const char *p = replacement; *p; ++p) {
        int group = -1;
        if (*p == '&')
            group = 0;
        else if (*p == '\\' && *++p >= '1' && *p <= '9')
            group = *p - '0';

        if (group >= 0) {
            if (matches[group].rm_so >= 0 &&
                write_range(line, (size_t)matches[group].rm_so, (size_t)matches[group].rm_eo) < 0)
                return -1;
        } else if (putchar((unsigned char)*p) == EOF) {
            return -1;
        }
    }
    return puts(line + matches[0].rm_eo) == EOF ? -1 : 0;
}

int main(int argc, char **argv)
{
    setlocale(LC_ALL, "");
    if (argc != 4) {
        fprintf(stderr, "Usage: %s ERE REPLACEMENT TEXT\n", argv[0]);
        return 2;
    }
    if (strchr(argv[3], '\n')) {
        fputs("Input must be a single line\n", stderr);
        return 2;
    }
    regex_t regex;
    int error = regcomp(&regex, argv[1], REG_EXTENDED);
    if (error != 0) {
        regex_error(error, &regex);
        return 2;
    }
    int result = 2;
    if (validate(argv[2], regex.re_nsub) == 0) {
        regmatch_t matches[10];
        error = regexec(&regex, argv[3], 10, matches, 0);
        if (error == 0)
            result = substitute(argv[3], argv[2], matches) == 0 ? 0 : 2;
        else if (error == REG_NOMATCH)
            result = puts(argv[3]) == EOF ? 2 : 0;
        else
            regex_error(error, &regex);
    }
    regfree(&regex);
    return fflush(stdout) == EOF ? 2 : result;
}
