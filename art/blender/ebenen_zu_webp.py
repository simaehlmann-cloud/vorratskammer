"""PNG-Ebenen aus render_ebenen.py in WebP umwandeln (Pillow, numpy).

Ebenen: Grundschleier des Schattenfängers entfernen und Ränder weich
auslaufen lassen, damit keine Kanten der Ausschnitte sichtbar sind.
Aufruf: python ebenen_zu_webp.py <ebenen-ordner> app/assets/rooms/speisekammer
"""
import os, numpy as np
from PIL import Image
import sys
src, dst = sys.argv[1], sys.argv[2]  # ebenen-Ordner, app/assets/rooms/speisekammer
os.makedirs(dst,exist_ok=True); tot=0
F=14  # Randbreite in px, auf der Ebenen auslaufen
for f in sorted(os.listdir(src)):
    if not f.endswith('.png'): continue
    im=Image.open(os.path.join(src,f)); out=os.path.join(dst,f[:-4]+'.webp')
    if f=='basis.png':
        im.convert('RGB').save(out,'WEBP',quality=82,method=6)
    else:
        a=np.array(im.convert('RGBA')).astype(np.float32)
        al=a[...,3]/255
        al=np.clip((al-0.045)/0.955,0,1)         # Grundschleier des Schattenfängers weg
        h,w=al.shape
        y=np.minimum(np.arange(h),np.arange(h)[::-1])[:,None]
        x=np.minimum(np.arange(w),np.arange(w)[::-1])[None,:]
        d=np.minimum(x,y)/F; ramp=np.clip(d,0,1); ramp=ramp*ramp*(3-2*ramp)
        a[...,3]=al*ramp*255
        Image.fromarray(a.round().astype(np.uint8),'RGBA').save(out,'WEBP',quality=85,method=6,alpha_quality=90)
    tot+=os.path.getsize(out)
print('gesamt KB',tot//1024)
