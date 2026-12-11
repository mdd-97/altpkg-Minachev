#!/usr/bin/env python3
import pathlib,subprocess,tempfile,os,sys,difflib
base=pathlib.Path(__file__).resolve().parents[1]
trace_dir=os.environ.get('LAB07_TRACE_DIR')
if trace_dir:pathlib.Path(trace_dir).mkdir(parents=True,exist_ok=True)
# Four independent executions; compare program log and termination marker.
cases=[('normal',[],0),('read-error',['--inject=read:error=EIO:when=2'],20),
 ('signals',['--inject=openat:signal=SIGUSR1:when=5','--inject=read:retval=0:signal=SIGUSR2:when=3+'],0),
 ('handler-error',['--inject=rt_sigaction:error=EPERM:when=2','--inject=read:signal=SIGUSR2:when=3'], -12)]
failed=0
for name,args,rc in cases:
 with tempfile.TemporaryDirectory(prefix='sequence-') as td:
  p=pathlib.Path(td)
  r=subprocess.run(['strace','-o',str(p/'trace')]+args+[str(base/'sources/sequence'),str(p/'output')],cwd=p,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
  text=(p/'output').read_text()
  trace=(p/'trace').read_text()
  if trace_dir:
   (pathlib.Path(trace_dir)/('sequence-'+name+'.strace')).write_text(trace)
   (pathlib.Path(trace_dir)/('sequence-'+name+'.output')).write_text(text)
  if r.returncode<0:
   marker=[x for x in trace.splitlines() if x.startswith('+++ killed by')]
   text+='\n'.join(marker)+'\n'
  if '--show' in sys.argv:print(f'---{name} rc={r.returncode}---\n{text}',end='');continue
  want=(base/f'check/sequence-{name}.expected').read_text()
  ok=text==want and r.returncode==rc
  print(('PASS ' if ok else 'FAIL ')+name+f' rc={r.returncode}')
  if not ok:
   failed+=1;print(''.join(difflib.unified_diff(want.splitlines(True),text.splitlines(True))),end='')
print(f'SEQUENCE_TESTS_FAIL={failed}')
sys.exit(bool(failed))
