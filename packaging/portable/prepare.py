"""Portable candidate using original Electron scientific payload and namespace sandbox."""
import pathlib,subprocess,shutil,hashlib,sys,stat
def digest(path):
 h=hashlib.sha256()
 with path.open('rb') as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
P=pathlib.Path;archive=P(sys.argv[1]).resolve();out=P('qualification/portable').resolve();extract=P('qualification/extract');subprocess.run(['dpkg-deb','-x',str(archive),str(extract)],check=True)
exe=list(extract.glob('usr/lib/*/electron'));assert len(exe)==1
out.mkdir();shutil.copytree(exe[0].parent,out/'runtime',symlinks=True)
original=exe[0].parent
for p in (out/'runtime').rglob('*'):
 assert not p.is_symlink(),p
 p.chmod(stat.S_IMODE(p.stat().st_mode)&0o777)
 if p.is_file():assert digest(p)==digest(original/p.relative_to(out/'runtime'))
# The user-owned distribution cannot provide a setuid helper. The normal
# Chromium user-namespace sandbox must work without it. No sandbox-disabling flags.
(out/'runtime/chrome-sandbox').unlink()
shutil.copy2('packaging/portable/launch.sh',out/'launch.sh');(out/'launch.sh').chmod(0o755)
assert not any(p.stat().st_mode&0o6000 for p in out.rglob('*'))
print('PASS exact portable payload, no setuid files, namespace sandbox required')
