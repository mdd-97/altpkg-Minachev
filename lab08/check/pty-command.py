#!/usr/bin/env python3
import os,pty,select,time,sys,struct,termios,fcntl,shlex,pathlib
mode,output,hasher=sys.argv[1:]
command='hsh-run --pty '+shlex.quote(hasher)+' -- /usr/bin/keyscan'
pid,fd=pty.fork()
if pid==0:
    os.environ['TERM']='xterm'; os.environ['LC_ALL']='C'
    os.execvp('script',['script','-qec',command,output])
fcntl.ioctl(fd,termios.TIOCSWINSZ,struct.pack('HHHH',24,100,0,0))
data=b''; sent=False; esc=False; start=time.monotonic(); tick=start
while time.monotonic()-start<15:
    if select.select([fd],[],[],0.1)[0]:
        try: chunk=os.read(fd,65536)
        except OSError: break
        if not chunk: break
        data+=chunk
    if not sent and b'ESC exits' in data:
        os.write(fd,b'\x1bOP'); sent=True; tick=time.monotonic()
    if sent and not esc and time.monotonic()-tick>0.6:
        os.write(fd,b'\x1b');esc=True
done,status=os.waitpid(pid,os.WNOHANG)
if not done:
    os.kill(pid,9);os.waitpid(pid,0);raise SystemExit('PTY timeout')
rc=os.waitstatus_to_exitcode(status)
assert rc==0,(rc,data)
assert b'margin=2' in data,data
assert (b'name=KEY_F(1)' in data)==(mode=='on'),data
if mode=='off': assert b'code=27 name=^[' in data,data
print(f'INSTALLED_PTY_PASS mode={mode} exit={rc} transcript={output}')
