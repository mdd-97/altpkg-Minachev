#include <locale.h>
#include <libintl.h>
#include <stdio.h>
#define _(message) gettext(message)
int main(void)
{
    if (!setlocale(LC_ALL, "") ||
        !bindtextdomain(DOMAIN, LOCALEDIR) ||
        !textdomain(DOMAIN))
        return 2;
    /* TRANSLATORS: Heading of the command-line demo. */
    puts(_("Message catalog demo"));
    puts(_("Inspect the local files now."));
    puts(_("Output is ready."));
    /* TRANSLATORS: %u is the number of files. */
    for (unsigned n = 1; n <= 3; ++n)
        printf(_("Found %u files\n"), n);
    return 0;
}
