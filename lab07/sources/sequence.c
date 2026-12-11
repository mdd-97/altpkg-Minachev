#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
static int logfd;static volatile sig_atomic_t count;
static void info(int s){(void)s;int saved=errno;const char t[]="SIGUSR1 info\n";
 if(write(logfd,t,sizeof t-1)!=sizeof t-1)_exit(21);
 errno=saved;}
static void stop(int s){(void)s;int saved=errno;const char t[]="SIGUSR2 tick\n";
 if(write(logfd,t,sizeof t-1)!=sizeof t-1)_exit(21);
 if(++count==2){const char end[]="signal limit\n";
 if(write(logfd,end,sizeof end-1)!=sizeof end-1)_exit(21);
 _exit(0);}errno=saved;}
static int fail(const char *s){if(dprintf(logfd,"error %s: %s\n",s,strerror(errno))<0)return 22;
 return 20;}
int main(int argc,char **argv){
 if(argc!=2)return 2;
 logfd=open(argv[1],O_WRONLY|O_CREAT|O_TRUNC,0600);
 if(logfd<0)return 3;
 struct sigaction sa={0};sigemptyset(&sa.sa_mask);sa.sa_handler=info;
 if(sigaction(SIGUSR1,&sa,NULL)<0){int rc=fail("sigaction USR1");
 if(rc==22)return rc;}
 sa.sa_handler=stop;
 if(sigaction(SIGUSR2,&sa,NULL)<0){int rc=fail("sigaction USR2");
 if(rc==22)return rc;}
 for(int i=0;i<6;i++){
  int fd=open("sequence.data",O_RDWR|O_CREAT|O_TRUNC,0600);
 if(fd<0)return fail("open");
  if(write(fd,"ABC",3)!=3)return fail("write");
  if(lseek(fd,0,SEEK_SET)<0)return fail("lseek");
 char b[4];ssize_t n=read(fd,b,3);
 if(n<0)return fail("read");
  if(close(fd)<0)return fail("close");
 if(dprintf(logfd,"step %d read=%ld\n",i,(long)n)<0)return 22;
 }
 if(dprintf(logfd,"complete\n")<0)return 22;
 if(close(logfd)<0)return 23;
 return 0;
}
