#include <stdio.h>
#include <unistd.h>
int main(void){for(int i=0;i<4;i++)printf("pid=%ld\n",(long)getpid());return 0;}
