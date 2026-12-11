#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <string.h>
#include <unistd.h>
int unlink(const char *path){
 if(strstr(path,"KEEP"))return 0; /* Intentional simulation: report success, preserve file. */
 int (*next)(const char *)=(int (*)(const char *))dlsym(RTLD_NEXT,"unlink");
 if(!next){errno=ENOSYS;return -1;}return next(path);
}
