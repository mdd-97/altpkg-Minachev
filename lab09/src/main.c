#include "config.h"

#include <libintl.h>
#include <locale.h>
#include <stdio.h>

#define _(message) gettext(message)

int main(void)
{
    static const unsigned counts[] = {0, 1, 2, 4, 5, 11, 12, 14, 21, 22, 25, 101, 111};
    if (!setlocale(LC_ALL, "") ||
        !bindtextdomain(PACKAGE, LOCALEDIR) ||
        !bind_textdomain_codeset(PACKAGE, "UTF-8") ||
        !textdomain(PACKAGE))
        return 2;

    /* TRANSLATORS: Heading of the command-line demo. */
    puts(_("Message catalog demo"));
    puts(_("Inspect the local files now."));
    puts(_("Output is ready."));
#ifdef ENABLE_DETAILS
    puts(_("Detailed mode is enabled."));
#endif
    for (size_t i = 0; i < sizeof(counts) / sizeof(counts[0]); ++i) {
        unsigned n = counts[i];
        /* TRANSLATORS: %u is the number of files. */
        const char *format = ngettext("Found %u file\n", "Found %u files\n", n);
        printf(format, n);
    }
    return ferror(stdout) ? 2 : 0;
}
