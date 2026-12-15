"""Extract exact public desktop payloads; do not change the scientific code."""
import hashlib,pathlib,subprocess,urllib.request,shutil
base=pathlib.Path('macos-payloads');base.mkdir(exist_ok=True)
for name,repo,tag,filename,digest,folder in [
 ('studio','groundsurf-studio-web','v0.12.0-preview3.4.1-ubuntu-desktop-evaluation','GroundSurf-Studio-0.12.0-preview3.4.1-Ubuntu-amd64.deb','29ef58295da4fd17d3dd9983aab7a17c20d02fd356cb8d6b81c27dbcc80ea9b3','groundsurf-studio')]:
 p=base/filename
 u=f'https://github.com/wtzet-eng/{repo}/releases/download/{tag}/{filename}'
 with urllib.request.urlopen(u,timeout=60) as r,p.open('wb') as out:shutil.copyfileobj(r,out)
 with p.open('rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()==digest
 extract=base/(name+'-extract');subprocess.run(['dpkg-deb','-x',str(p),str(extract)],check=True)
 payload=base/name;shutil.copytree(extract/'usr/lib'/folder/'app',payload)
 assert (payload/'desktop/main.cjs').is_file() and (payload/'package.json').is_file()
 print('PASS checksum and payload extraction',name)
