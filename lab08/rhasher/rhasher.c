#include "config.h"
#include <rhash.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <ctype.h>
#include <unistd.h>
#ifdef HAVE_READLINE
#include <readline/readline.h>
#include <readline/history.h>
#endif
static void command(char *line) {
    char *p = line;
    while (isspace((unsigned char)*p)) p++;
    if (!*p) return;
    char *algo = p;
    while (*p && !isspace((unsigned char)*p)) p++;
    if (!*p) { fputs("rhasher: missing argument\n", stderr); return; }
    *p++ = '\0';
    while (isspace((unsigned char)*p)) p++;
    size_t n = strlen(p);
    while (n && (p[n-1] == '\n' || p[n-1] == '\r')) p[--n] = '\0';
    unsigned id = !strcasecmp(algo,"md5") ? RHASH_MD5 :
                  !strcasecmp(algo,"sha1") ? RHASH_SHA1 :
                  !strcasecmp(algo,"sha256") ? RHASH_SHA256 : 0;
    if (!id) { fputs("rhasher: unknown algorithm\n", stderr); return; }
    unsigned char digest[64];
    int rc;
    if (*p == '"') {
        p++; n = strlen(p);
        if (!n || p[n-1] != '"') { fputs("rhasher: unclosed quote\n", stderr); return; }
        p[--n] = '\0'; rc = rhash_msg(id, p, n, digest);
    } else {
        if (!*p) { fputs("rhasher: missing argument\n", stderr); return; }
        rc = rhash_file(id, p, digest);
    }
    if (rc < 0) { perror("rhasher"); return; }
    char result[256];
    rhash_print_bytes(result, digest, rhash_get_digest_size(id),
                      isupper((unsigned char)*algo) ? RHPR_BASE64 : RHPR_HEX);
    puts(result);
}
int main(void) {
    rhash_library_init();
    char *line = NULL; size_t capacity = 0;
#ifdef HAVE_READLINE
    if (isatty(STDIN_FILENO)) {
        while ((line = readline("rhasher> ")) != NULL) {
            if (*line) add_history(line);
            command(line); free(line);
        }
        return ferror(stdin) ? 1 : 0;
    }
#endif
    while (getline(&line, &capacity, stdin) >= 0) command(line);
    free(line);
    return ferror(stdin) ? 1 : 0;
}
