#!/usr/bin/env python3
"""Run script(1) inside a PTY and inject the xterm F1 sequence, then ESC."""
import os, pty, select, time, sys, pathlib, shlex, struct, termios, fcntl
exe, mode, margin, output = sys.argv[1:]
output = pathlib.Path(output).resolve()
output.parent.mkdir(parents=True, exist_ok=True)
pid, master = pty.fork()
if pid == 0:
    os.environ['TERM'] = 'xterm'
    os.environ['LC_ALL'] = 'C'
    os.execvp('script', ['script','-qec',shlex.quote(str(pathlib.Path(exe).resolve())),str(output)])
fcntl.ioctl(master, termios.TIOCSWINSZ, struct.pack('HHHH',24,100,0,0))
data = b''; deadline = time.monotonic()+12; sent = False; escaped = False; when = 0
status = None
while time.monotonic() < deadline:
    ready,_,_ = select.select([master],[],[],0.1)
    if ready:
        try: chunk = os.read(master,65536)
        except OSError: break
        if not chunk: break
        data += chunk
    if not sent and b'ESC exits' in data:
        os.write(master,b'\x1bOP'); sent=True; when=time.monotonic()
    if sent and not escaped and time.monotonic()-when > 0.6:
        os.write(master,b'\x1b'); escaped=True
    done,status_now=os.waitpid(pid,os.WNOHANG)
    if done: status=status_now; break
if status is None:
    done,status=os.waitpid(pid,os.WNOHANG)
    if not done:
        os.kill(pid,9); os.waitpid(pid,0)
        raise SystemExit('FAIL PTY timeout')
os.close(master)
rc=os.waitstatus_to_exitcode(status)
assert rc==0,(rc,data)
assert b'margin='+margin.encode() in data,data
if mode=='yes':
    assert b'name=KEY_F(1)' in data,data
else:
    assert b'name=KEY_F(1)' not in data and b'code=27 name=^[' in data,data
print(f'PTY PASS keypad={mode} margin={margin} F1_name={mode} exit={rc} transcript={output}')
