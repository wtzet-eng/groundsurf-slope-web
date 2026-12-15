"""Package the exact candidate prepared by prepare.py; no privileged files."""
import pathlib,sys,shutil,hashlib,tarfile,gzip,json
P=pathlib.Path;kind=sys.argv[1];label,title={'studio':('Studio-Preview341','GroundSurf Studio'),'gpr':('GPR-Beta2','GroundSurf GPR'),'thermal':('Thermal-J1','GroundSurf Thermal'),'slope':('Slope-S056','GroundSurf Slope Stability')}[kind]
name='GroundSurf-'+label+'-Linux-x64';p=P('qualification/portable');dist=P('dist');dist.mkdir(exist_ok=True)
archive=P(sys.argv[2]);notices=list(P('qualification/extract/usr/share/doc').iterdir());assert len(notices)==1;shutil.copytree(notices[0],p/'notices')
for f in ['install.sh','install.py','uninstall.sh']:shutil.copy2(P('packaging/portable')/f,p/f)
for f in p.glob('*.sh'):f.chmod(0o755)
(p/'package.json').write_text(json.dumps({'id':'groundsurf-'+kind+'-native-linux','title':title+' (Native desktop)'},indent=2))
(p/'README.txt').write_text(title+' — native Linux x86-64 research evaluation\n\nNo installed browser required. Requires compatible system libraries, Python 3.10+ for per-user installation, and a graphical Linux host allowing Chromium user namespaces. If restricted, use the supported .deb. No security bypass. Extract and run ./launch.sh, or run the .run installer without sudo. Use installed uninstall.sh to remove the package. User files are preserved.\n'+('J1 scientific screening workspace; separate advanced Python service not included.\n' if kind=='thermal' else ''))
def digest(f):
 h=hashlib.sha256()
 with f.open('rb') as s:
  for b in iter(lambda:s.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
tar=dist/(name+'-PORTABLE.tar.gz')
with tar.open('wb') as f,gzip.GzipFile(filename='',mode='wb',fileobj=f,mtime=0,compresslevel=3) as g,tarfile.open(fileobj=g,mode='w') as t:
 for q in [p,*sorted(p.rglob('*'))]:
  assert not q.is_symlink() and not q.stat().st_mode&0o6000,q
  info=t.gettarinfo(str(q),arcname=str(P(name)/q.relative_to(p)));info.uid=info.gid=0;info.uname=info.gname='';info.mtime=0
  if info.isfile():
   with q.open('rb') as f:t.addfile(info,f)
  else:t.addfile(info)
header='''#!/bin/sh
set -eu
[ "$(id -u)" != 0 ] || { echo 'Run without sudo.' >&2; exit 1; }
line=$(awk '/^__GROUNDSURF_ARCHIVE_BELOW__$/{print NR+1; exit}' "$0")
[ -n "$line" ]
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' HUP INT TERM
tail -n +"$line" "$0" > "$stage/payload.tar.gz"
printf '%s  %s\\n' 'HASH' "$stage/payload.tar.gz" | sha256sum -c -
tar -xzf "$stage/payload.tar.gz" -C "$stage"
sh "$stage/NAME/install.sh"
exit 0
__GROUNDSURF_ARCHIVE_BELOW__
'''.replace('HASH',digest(tar)).replace('NAME',name)
run=dist/(name+'-SETUP.run')
with run.open('wb') as f,tar.open('rb') as a:f.write(header.encode());shutil.copyfileobj(a,f)
run.chmod(0o755)
(dist/'SHA256SUMS.txt').write_text(''.join(f'{digest(f)}  {f.name}\n' for f in (tar,run)))
print('PASS built exact portable and self-extracting packages',kind)
