"""Extract exact public desktop payloads; do not change the scientific code."""
import hashlib,pathlib,subprocess,urllib.request,shutil
base=pathlib.Path('macos-payloads');base.mkdir(exist_ok=True)
for name,repo,tag,filename,digest,folder in [
 ('gpr','groundsurf-gpr-web','v1.0.0-beta.2','groundsurf-gpr_1.0.0-beta.2_amd64.deb','482980df6135e5f9754dc7660a32c8674ab059f50ec9198a9da2a98a71669036','groundsurf-gpr'),
 ('thermal','groundsurf-thermal-web','v0.7.2-j1-linux-desktop-evaluation','groundsurf-thermal-desktop_0.7.2-j1_amd64.deb','c9d00c7967f193170062b40646e2402bc5a4167b70e2beadd3f36b92b8a0dd16','groundsurf-thermal-desktop')]:
 p=base/filename
 u=f'https://github.com/wtzet-eng/{repo}/releases/download/{tag}/{filename}'
 with urllib.request.urlopen(u,timeout=60) as r,p.open('wb') as out:shutil.copyfileobj(r,out)
 with p.open('rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()==digest
 extract=base/(name+'-extract');subprocess.run(['dpkg-deb','-x',str(p),str(extract)],check=True)
 payload=base/name;shutil.copytree(extract/'usr/lib'/folder/'app',payload)
 assert (payload/'main.cjs').is_file() and (payload/'package.json').is_file()
 print('PASS checksum and payload extraction',name)
