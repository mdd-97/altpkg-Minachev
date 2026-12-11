#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <time.h>
int main(int argc,char **argv){srand((unsigned)time(NULL)^(unsigned)getpid());for(int i=0;i<4;i++)printf("%s %d\n",argc>1?argv[1]:"demo",rand());return 0;}
