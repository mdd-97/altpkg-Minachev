#include <stdio.h>
int main(void)
{
    puts("Message catalog demo");
    puts("Inspect the local files.");
    puts("Use the help menu.");
    for (unsigned n = 1; n <= 3; ++n)
        printf("Found %u files\n", n);
    return 0;
}
