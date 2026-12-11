#!/usr/bin/env python3
import os,subprocess,tempfile,pathlib,re,sys
base=pathlib.Path(__file__).resolve().parents[1]; exe=base/'sources/move'
expected=base/'check/move.expected'; result=[]
trace_dir=os.environ.get('LAB07_TRACE_DIR')
if trace_dir:pathlib.Path(trace_dir).mkdir(parents=True,exist_ok=True)
def run(cmd,env=None):
 return subprocess.run(list(map(str,cmd)),stdout=subprocess.PIPE,stderr=subprocess.PIPE,env=env)
with tempfile.TemporaryDirectory(prefix='move-test-') as td:
 p=pathlib.Path(td);os.chdir(p); payload=bytes(range(256))*2
 def reset():
  for f in p.iterdir():
   if f.is_file():f.chmod(0o600);f.unlink()
   elif f.is_dir():f.chmod(0o700);f.rmdir()
  (p/'source').write_bytes(payload)
 def record(name,r,code,src,dst,msg):
  actual=(r.returncode,(p/'source').exists(),(p/'dest').exists(),r.stderr.decode().strip())
  want=(code,src,dst,msg)
  if actual!=want:raise AssertionError((name,actual,want))
  if src:
   (p/'source').chmod(0o600)
   assert (p/'source').read_bytes()==payload
  if dst:assert (p/'dest').read_bytes()==payload
  if trace_dir and (p/'trace').exists():
   (pathlib.Path(trace_dir)/(name+'.strace')).write_bytes((p/'trace').read_bytes())
  result.append(f'{name}: rc={code} source={int(src)} dest={int(dst)} stderr={msg}')
 reset();(p/'dest').write_text('old target');r=run([exe,'source','dest']);record('normal-overwrite',r,0,False,True,'')
 reset();r=run([exe]);record('arguments',r,2,True,False,'usage: move SOURCE DEST')
 reset();r=run([exe,'absent','dest']);record('missing',r,3,True,False,'open source: No such file or directory')
 reset();(p/'source').chmod(0);r=run([exe,'source','dest']);record('source-permission',r,3,True,False,'open source: Permission denied')
 reset();(p/'locked').mkdir();(p/'locked').chmod(0o500);r=run([exe,'source','locked/dest']);record('dest-permission',r,4,True,False,'open dest: Permission denied');assert not (p/'locked/dest').exists()
 reset();r=run(['strace','-y','-o','baseline','-e','trace=read,write,openat,close,unlink',exe,'source','dest']);assert r.returncode==0
 counts={}; positions={}
 for line in (p/'baseline').read_text().splitlines():
  m=re.match(r'(\w+)\(',line)
  if not m:continue
  call=m[1];counts[call]=counts.get(call,0)+1
  if call=='read' and '/source>' in line:positions.setdefault('read',counts[call])
  if call=='write' and '/dest>' in line:positions.setdefault('write',counts[call])
  if call=='close' and '/source>' in line:positions['close-source']=counts[call]
  if call=='close' and '/dest>' in line:positions['close-dest']=counts[call]
  if call=='unlink' and 'source' in line:positions['unlink-source']=counts[call]
 if trace_dir:(pathlib.Path(trace_dir)/'move-baseline.strace').write_bytes((p/'baseline').read_bytes())
 result.append('positions: '+','.join(f'{k}={v}' for k,v in sorted(positions.items())))
 for name,call,key,code,src,dst,msg,error in [
 ('inject-read','read','read',5,True,False,'read: Input/output error','EIO'),
 ('inject-write','write','write',6,True,False,'write: No space left on device','ENOSPC'),
 ('inject-close-source','close','close-source',7,True,False,'close source: Input/output error','EIO'),
 ('inject-close-dest','close','close-dest',8,True,False,'close dest: Input/output error','EIO'),
 ('inject-unlink','unlink','unlink-source',9,True,False,'unlink source: Permission denied','EACCES')]:
  reset();r=run(['strace','-o','trace',f'--inject={call}:error={error}:when={positions[key]}',exe,'source','dest']);record(name,r,code,src,dst,msg)
 reset();r=run(['strace','-o','trace',f'--inject=read:retval=0:when={positions["read"]}',exe,'source','dest']);record('false-eof',r,5,True,False,'short copy: Input/output error')
 for name in ['KEEP-source','ordinary']:
  reset();(p/name).write_bytes(payload)
  env=dict(os.environ,LD_PRELOAD=str(base/'sources/keep-unlink.so'))
  r=run([exe,name,'dest'],env);assert r.returncode==0
  assert (p/name).exists()==('KEEP' in name)
  assert (p/'dest').read_bytes()==payload
  result.append(f'preload {name}: rc=0 preserved={int((p/name).exists())}')
text='\n'.join(result)+'\n';print(text,end='')
if '--show' in sys.argv:sys.exit(0)
if text!=expected.read_text():
 import difflib
 print(''.join(difflib.unified_diff(expected.read_text().splitlines(True),text.splitlines(True))),end='');sys.exit(1)
print('MOVE_ALL_PASS')
