#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
static void diag(const char *op,int e){fprintf(stderr,"%s: %s\n",op,strerror(e));}
int main(int argc,char **argv){
 if(argc!=3){fprintf(stderr,"usage: move SOURCE DEST\n");return 2;}
 int s=open(argv[1],O_RDONLY); if(s<0){diag("open source",errno);return 3;}
 struct stat a,b; int rc=0,d=-1;
 if(fstat(s,&a)<0){diag("stat source",errno);rc=11;goto done;}
 int exists=stat(argv[2],&b);
 if(exists==0 && a.st_dev==b.st_dev && a.st_ino==b.st_ino){diag("same file",EINVAL);rc=4;goto done;}
 if(exists<0 && errno!=ENOENT){diag("stat dest",errno);rc=4;goto done;}
 d=open(argv[2],O_WRONLY|O_CREAT|O_TRUNC,0600);
 if(d<0){diag("open dest",errno);rc=4;goto done;}
 char buf[64]; off_t copied=0;
 for(;;){ssize_t n=read(s,buf,sizeof buf);if(n<0){if(errno==EINTR)continue;diag("read",errno);rc=5;break;}if(!n)break;
  ssize_t off=0;while(off<n){ssize_t w=write(d,buf+off,(size_t)(n-off));if(w<0 && errno==EINTR)continue;if(w<=0){diag("write",w==0?EIO:errno);rc=6;break;}off+=w;copied+=w;}if(rc)break;
 }
 if(!rc && S_ISREG(a.st_mode) && copied!=a.st_size){diag("short copy",EIO);rc=5;}
 done:
 if(close(s)<0){diag("close source",errno);if(!rc)rc=7;}
 if(d>=0){if(close(d)<0){diag("close dest",errno);if(!rc)rc=8;}
  if(rc){if(unlink(argv[2])<0 && errno!=ENOENT){diag("rollback dest",errno);return 10;}}
  else if(unlink(argv[1])<0){
   diag("unlink source",errno);rc=9;
   if(unlink(argv[2])<0 && errno!=ENOENT){diag("rollback dest",errno);return 10;}
  }
 }
 return rc;
}
