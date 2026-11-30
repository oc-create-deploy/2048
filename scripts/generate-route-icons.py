"""Export editable Merge Routes SVG using resvg, then derive platform icon sizes.
Install optional renderer outside repo: npm install --prefix /tmp/merge-brand-tools @resvg/resvg-js
Run from repo root: python3 scripts/generate-route-icons.py
"""
from pathlib import Path
import json
import os
import subprocess
from PIL import Image

root = Path(__file__).resolve().parents[1]
subprocess.run(['node', '-e', '''
const fs=require('fs');
const {Resvg}=require(process.argv[1]);
const r=new Resvg(fs.readFileSync('assets/app_icon.svg'),{
 font:{fontFiles:['assets/fonts/Fredoka.ttf'],loadSystemFonts:false},
 fitTo:{mode:'width',value:1024}});
fs.writeFileSync('assets/app_icon_source.png',r.render().asPng());
''', os.environ.get('RESVG_MODULE', '/tmp/merge-brand-tools/node_modules/@resvg/resvg-js')], cwd=root, check=True)
source = Image.open(root/'assets/app_icon_source.png').convert('RGB')
source.save(root/'assets/app_icon_source.png')
def write(path, size):
    source.resize((size,size),Image.LANCZOS).save(root/path)

catalog=root/'ios/Runner/Assets.xcassets/AppIcon.appiconset'
for icon in json.loads((catalog/'Contents.json').read_text())['images']:
    write((catalog/icon['filename']).relative_to(root),round(float(icon['size'].split('x')[0])*float(icon['scale'][:-1])))
for density,size in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
    write(Path(f'android/app/src/main/res/mipmap-{density}/ic_launcher.png'),size)
for size in [16,32,64,128,256,512,1024]:
    write(Path(f'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{size}.png'),size)
for size in [192,512]:
    write(Path(f'web/icons/Icon-{size}.png'),size)
    # Maskable variants use a smaller composition inside the safe central zone.
    masked=Image.new('RGB',(size,size),'#a6e0fc')
    art=source.resize((round(size*.8),round(size*.8)),Image.LANCZOS)
    masked.paste(art,((size-art.width)//2,(size-art.height)//2))
    masked.save(root/f'web/icons/Icon-maskable-{size}.png')
write(Path('web/favicon.png'),32)
write(Path('assets/route_mark.png'),192)
source.save(root/'windows/runner/resources/app_icon.ico',sizes=[(16,16),(32,32),(48,48),(64,64),(128,128),(256,256)])
print('Exported opaque RGB iOS/Android/macOS/web/Windows icons and shared menu mark.')
