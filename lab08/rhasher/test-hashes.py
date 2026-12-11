#!/usr/bin/env python3
import subprocess, pathlib, tempfile, base64
with tempfile.TemporaryDirectory() as d:
    p = pathlib.Path(d)/'data'; p.write_bytes(b'abc')
    commands, expected = [], []
    for alg in ('md5','sha1','sha256'):
        value = subprocess.check_output([alg+'sum',str(p)], text=True).split()[0]
        for source in ('"abc"',str(p)):
            commands.extend([alg+' '+source, alg.upper()+' '+source])
            expected.extend([value,base64.b64encode(bytes.fromhex(value)).decode()])
    commands[0:0] = ['bad "abc"', 'md5 /rdsu-no-such-file', 'md5 "unfinished']
    r = subprocess.run(['./rhasher'],input='\n'.join(commands)+'\n',text=True,capture_output=True,timeout=10)
    assert r.returncode == 0, r
    assert r.stdout.splitlines() == expected, (r.stdout,expected)
    assert 'unknown algorithm' in r.stderr and 'No such file' in r.stderr and 'unclosed quote' in r.stderr, r.stderr
    print('12 hash comparisons PASS; errors continued; pipe EOF exit=0')
