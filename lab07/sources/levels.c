#include <fcntl.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
__attribute__((noinline)) int demo(const char *text){
 size_t n=strlen(text);int k=atoi("7");int fd=open("/dev/null",O_WRONLY);
 if(fd<0)return 1;
 if(write(fd,text,n)!=(ssize_t)n)return 2;
 if(close(fd))return 3;
 return k==7?0:4;
}
int main(int argc,char **argv){return demo(argc>1?argv[1]:"example");}
