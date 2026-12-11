#!/usr/bin/env python3
# Temporary loopback transport for legacy APT; official p11 bytes are fetched by curl.
import http.server, pathlib, hashlib, subprocess, tempfile, os
root=pathlib.Path.home()/'rdsu-lab08/transport-cache';root.mkdir(exist_ok=True)
class Handler(http.server.BaseHTTPRequestHandler):
 def do_GET(self):
  if not self.path.startswith('/pub/distributions/ALTLinux/p11/branch/') or '..' in self.path:
   self.send_error(403);return
  path=root/hashlib.sha256(self.path.encode()).hexdigest()
  if not path.exists():
   fd,name=tempfile.mkstemp(dir=root);os.close(fd)
   r=subprocess.run(['curl','-fsSL','--retry','2','--max-time','180','https://ftp.altlinux.org'+self.path,'-o',name])
   if r.returncode:
    os.unlink(name);self.send_error(404);return
   os.replace(name,path)
  self.send_response(200);self.send_header('Content-Length',str(path.stat().st_size));self.end_headers()
  try:
   with path.open('rb') as f:
    while True:
     b=f.read(1024*1024)
     if not b:break
     self.wfile.write(b)
  except (BrokenPipeError,ConnectionResetError):pass
 def do_HEAD(self):
  self.send_response(200);self.end_headers()
http.server.ThreadingHTTPServer(('127.0.0.1',18077),Handler).serve_forever()
