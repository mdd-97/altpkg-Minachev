#include "regex-util.h"
#include <stdio.h>
#include <stdlib.h>

void regex_error(int error, const regex_t *regex)
{
    size_t size = regerror(error, regex, NULL, 0);
    char *message = malloc(size);
    if (message == NULL) {
        perror("malloc");
        return;
    }
    regerror(error, regex, message, size);
    fprintf(stderr, "%s\n", message);
    free(message);
}
