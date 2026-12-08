"""Build and audit the three release ZIPs with Python's standard library."""
import argparse, pathlib, json, hashlib, zipfile, struct, re, urllib.parse
ROOT=pathlib.Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser();parser.add_argument('--out',type=pathlib.Path,default=ROOT/'dist');args=parser.parse_args();args.out.mkdir(parents=True,exist_ok=True)
plan=json.loads((ROOT/'release-plan.json').read_text(encoding='utf8'));assets=[]
def sha(b):return hashlib.sha256(b).hexdigest()
def archive_bytes(p):
 b=p.read_bytes()
 if p.suffix.lower() in {'.ps1','.md','.txt','.json','.py','.yml','.yaml'}:
  b=b.replace(b'\r\n',b'\n')
  if p.suffix.lower()=='.ps1':b=b.replace(b'\n',b'\r\n')
 return b
for item in plan['packages']:
 folder=ROOT/item['directory'];files=sorted(p for p in folder.rglob('*') if p.is_file())
 assert files and not any(set(p.relative_to(folder).parts)&{'State','Backups','Originals','__pycache__'} for p in files)
 for p in files:
  assert p.suffix.lower() not in {'.exe','.dll','.dbo','.x','.gam','.sav','.lock','.pyc'},p
  if p.suffix.lower() in {'.ps1','.json','.md','.txt'}:
   text=p.read_text(encoding='utf-8-sig')
   assert not re.search(r'(?i)C:[\\/]Users[\\/]|(?:gh[pousr]_[A-Za-z0-9]{20,})|github_pat_',text),p
  if p.suffix=='.ps1':assert p.read_bytes().isascii(),p
 manifests=[folder/'manifest.json']+sorted((folder/'DLC').glob('*/manifest.json')) if (folder/'DLC').exists() else [folder/'manifest.json']
 for mp in manifests:
  m=json.loads(mp.read_text(encoding='utf8'));assert m['version']==item['version']
  for r in m['files']:
   root=folder/'Payload' if r.get('payloadSet','Core')=='Core' else folder/'DLC'/r['payloadSet']/'Payload'
   p=root/r['path'];b=p.read_bytes();assert sha(b)==r['mod_sha256'],p
   if p.suffix=='.dds':assert b[:4]==b'DDS ' and b[84:88]==b'DXT1' and struct.unpack_from('<II',b,12)==(512,512) and struct.unpack_from('<I',b,28)[0]==10 and len(b)==174904,p
   if p.suffix=='.bmp':assert b[:2]==b'BM' and struct.unpack_from('<ii',b,18)==(60,78) and struct.unpack_from('<H',b,28)[0]==24,p
   if p.suffix=='.png':assert b[:8]==b'\x89PNG\r\n\x1a\n' and struct.unpack_from('>II',b,16)==(512,512),p
 dest=args.out/item['asset_name']
 with zipfile.ZipFile(dest,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
  for p in files:
   info=zipfile.ZipInfo(item['archive_root']+'/'+p.relative_to(folder).as_posix(),date_time=(2026,12,8,0,0,0));info.compress_type=zipfile.ZIP_DEFLATED;z.writestr(info,archive_bytes(p))
 with zipfile.ZipFile(dest) as z:
  assert z.testzip() is None
  for p in files:assert z.read(item['archive_root']+'/'+p.relative_to(folder).as_posix())==archive_bytes(p)
 assets.append(dict(name=dest.name,sha256=sha(dest.read_bytes()),bytes=dest.stat().st_size,files=len(files)))
# Check the repository's Markdown file references and public privacy boundary.
for p in ROOT.rglob('*.md'):
 if '.git' in p.parts or args.out in p.parents:continue
 text=p.read_text(encoding='utf8');assert not re.search(r'(?i)C:[\\/]Users[\\/]',text),p
 for link in re.findall(r'\]\(([^\s)]+)\)',text):
  if link.startswith(('http:','https:','#','mailto:')):continue
  target=urllib.parse.unquote(link.split('#')[0]);assert (p.parent/target).exists(),(p,target)
manifest=args.out/'SHA256SUMS.txt';manifest.write_text(''.join(r['sha256']+'  '+r['name']+'\n' for r in assets),encoding='ascii')
(args.out/'release-assets.json').write_text(json.dumps(assets,indent=2)+'\n',encoding='utf8')
print(json.dumps(dict(status='verified',assets=assets),indent=2))
