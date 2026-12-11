#!/usr/bin/env python3
import pathlib,subprocess,tempfile,os,re,sys
base=pathlib.Path(__file__).resolve().parents[1]
env=dict(os.environ,LC_ALL='C')
def run(cmd,**kw):return subprocess.run(list(map(str,cmd)),stdout=subprocess.PIPE,stderr=subprocess.PIPE,env=env,**kw)
def trace(args,cmd,**kw):
 r=run(['strace']+args+list(map(str,cmd)),**kw);assert r.returncode==0,(cmd,r.stderr.decode());return r.stderr.decode()
mode=sys.argv[1]
with tempfile.TemporaryDirectory(prefix='check-lab07-') as td:
 p=pathlib.Path(td)
 if mode=='streams':
  r=run(['strace','/bin/true']);assert r.returncode==0 and not r.stdout and b'execve' in r.stderr
  t=trace([],['/bin/ls',base/'sources']);s=trace(['-c'],['/bin/ls',base/'sources']);assert len(t.splitlines())>len(r.stderr.splitlines()) and 'calls' in s and 'errors' in s
 elif mode=='filters':
  cmd=['/bin/ls',base/'sources'];counts=[]
  for args in [[],['-e','trace=file'],['-e','trace=openat'],['-e','trace=openat','-P','/etc/ld.so.cache'],['-e','trace=openat','-P','/etc/ld.so.cache','-z']]:counts.append(len(trace(args,cmd).splitlines()))
  assert all(a>=b for a,b in zip(counts,counts[1:])),counts
  t=trace(['-y'],cmd);assert '3</etc/ld.so.cache>' in t
  r=run(['env','-i','PATH=/bin:/usr/bin','MARKER=lab07','strace','-v','/bin/true']);assert b'MARKER=lab07' in r.stderr
 elif mode=='children':
  cmd=['/bin/sh','-c','for i in 1 2 3 4; do /bin/ls / >/dev/null; /bin/true; done']
  a=trace([],cmd);b=trace(['-f','-o',p/'follow'],cmd);b=(p/'follow').read_text()
  assert len(b)>=2*len(a)
  assert all(re.match(r'^\d+ ',s) for s in b.splitlines())
  assert len(re.findall(r'execve\(.*= 0$',b,re.M))==9
  assert 'SIGCHLD' in b
 elif mode=='stack':
  src=base/'sources/levels';dest=p/'stripped';dest.write_bytes(src.read_bytes());dest.chmod(0o700)
  assert run(['strip',dest]).returncode==0
  a=trace(['-k','-e','trace=write'],[src,'hello']);b=trace(['-k','-e','trace=write'],[dest,'hello']);assert '(demo+' in a and '(demo+' not in b
 elif mode=='levels':
  exe=base/'sources/levels';s=trace([],[exe,'hello']);l=run(['ltrace','-F',base/'env/ltrace.conf',exe,'hello']);assert l.returncode==0
  t=l.stderr.decode();assert all(x in t for x in ['strlen(', 'open(', 'write(', 'close(']) and ('atoi(' in t or 'strtol(' in t),t
  assert 'openat(' in s and 'write(' in s
  static=p/'levels-static';r=run(['gcc','-g','-O0','-fno-builtin','-static','-L'+os.environ.get('LAB07_STATIC_LIB','/usr/lib64'),base/'sources/levels.c','-o',static]);assert r.returncode==0,r.stderr
  r=run(['ltrace',static,'hello']);assert not re.search(r'\b(open|strlen|strtol|write|close)\(',r.stderr.decode())
 elif mode=='preload':
  normal=[];fixed=[]
  for i in range(3):
   normal.append(run([base/'sources/random-demo','test']).stdout)
   e=dict(env,LD_PRELOAD=str(base/'sources/fixed-rand.so'))
   fixed.append(subprocess.check_output([str(base/'sources/random-demo'),'test'],env=e))
  assert len(set(normal))>1 and all(x==(base/'check/random-fixed.expected').read_bytes() for x in fixed)
  for data in normal:
   text=data.decode()
   values=re.findall(r'^test (\d+)$',text,re.M)
   assert len(values)==4 and all(0<=int(x)<=2147483647 for x in values)
   normalized=re.sub(r'(?m)^test [0-9]+$', 'test RANDOM',text)
   assert normalized==(base/'check/random-normal.expected').read_text()
  assert b' U rand@' in run(['nm','-D',base/'sources/random-demo']).stdout
 elif mode=='modes':
  outs=[]
  for when in ['2','2+']:
   t=trace([f'--inject=getpid:retval=123:when={when}'],[base/'sources/calls']);outs.append(t.count('123 (INJECTED)'))
  assert outs==[1,3],outs
 elif mode=='yama':
  assert pathlib.Path('/proc/sys/kernel/yama/ptrace_scope').read_text().strip()=='1'
  # Double fork: target is reparented to init, so it is not our descendant.
  pid=os.fork()
  if pid==0:
   c=os.fork()
   if c:os._exit(0)
   (p/'pid').write_text(str(os.getpid()));os.execl('/bin/sleep','sleep','30')
  os.waitpid(pid,0)
  import time,signal
  for _ in range(100):
   if (p/'pid').exists():break
   time.sleep(.01)
  target=int((p/'pid').read_text())
  try:
   a=run(['strace','-p',target],timeout=5);b=run(['gdb','-nx','-batch','-iex','set debuginfod enabled off','-ex',f'attach {target}'],timeout=10)
   assert a.returncode!=0 and b'Operation not permitted' in a.stderr
   assert b'Operation not permitted' in b.stdout+b.stderr
  finally:os.kill(target,signal.SIGTERM)
 elif mode=='package':
  t=(base/'logs/package-negative-summary.log').read_text()
  assert 'PACKAGE_NEGATIVE_PASS' in t
  assert re.search(r'package-bad-reference exit=[1-9]',t) and re.search(r'package-no-strace exit=[1-9]',t)
  assert 'package-restored exit=0' in t and 'package-dependency-restored exit=0' in t
  bad=(base/'logs/package-bad-reference.log').read_text()
  assert 'FAIL normal' in bad and '(%check)' in bad
  missing=(base/'logs/package-no-strace-retry.log').read_text()
  assert re.search(r"FileNotFoundError:.*'strace'",missing)
  for name in ['package-restored-proxy.log','package-dependency-restored.log']:
   text=(base/'logs'/name).read_text()
   assert 'SEQUENCE_TESTS_FAIL=0' in text and 'PASS handler-error' in text
 else:raise ValueError(mode)
print('checked '+mode)
