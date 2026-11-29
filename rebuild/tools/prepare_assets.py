from PIL import Image
from pathlib import Path
import urllib.request
import numpy as np
root=Path(__file__).resolve().parents[1]
sources=root/'source_art'
sources.mkdir(exist_ok=True)
urls={
'characters':'https://d2ol7oe51mr4n9.cloudfront.net/user_3MFSKlQbZUjdIlj6Oe9VCG1Di0f/a1bb64bd-f6b6-42d2-8137-c3bb52831858.png',
'terrain':'https://d2ol7oe51mr4n9.cloudfront.net/user_3MFSKlQbZUjdIlj6Oe9VCG1Di0f/b914b190-61cd-4bdf-b47a-ab732334a49a.png',
'effects':'https://d2ol7oe51mr4n9.cloudfront.net/user_3MFSKlQbZUjdIlj6Oe9VCG1Di0f/17927a24-371f-4c3a-bade-1ef61531fe37.png'}
def source(name):
 p=sources/(name+'.png')
 if not p.exists(): urllib.request.urlretrieve(urls[name],p)
 return Image.open(p).convert('RGBA')
def crop(im,box):
 w,h=im.size
 return im.crop(tuple(round(v*s) for v,s in zip(box,[w,h,w,h])))
def clean(im):
 a=np.array(im)
 rgb=a[:,:,:3].astype(float)
 sat=rgb.max(2)-rgb.min(2)
 if np.mean(a[:,:,3]<240)<0.05:
  a[:,:,3]=np.minimum(a[:,:,3],np.clip((sat-7)*12,0,255).astype('uint8'))
 return Image.fromarray(a)
def save(im,name,canvas=False):
 p=root/'assets'/(name+'.png')
 p.parent.mkdir(parents=True,exist_ok=True)
 if canvas:
  im=clean(im)
  b=im.getbbox()
  if b: im=im.crop(b)
  im.thumbnail((260,170))
  out=Image.new('RGBA',(280,200))
  out.alpha_composite(im,((280-im.width)//2,185-im.height))
  im=out
 im.save(p)
c=source('characters')
# Manually delimited individual poses; no uniform grid across character rows.
groups={'idle':[(x,0,x+0.076,0.145) for x in [0.018,0.086,0.155,0.224,0.294]],
'walk':[(x,0,x+0.082,0.145) for x in [0.405,0.488,0.57,0.653,0.737,0.821,0.904]],
'jump':[(x,0.151,y,0.302) for x,y in [(0.012,0.085),(0.085,0.159),(0.16,0.227),(0.23,0.289)]],
'attack':[(x,0.15,y,0.301) for x,y in [(0.462,0.548),(0.548,0.65),(0.65,0.765),(0.765,0.89),(0.895,0.985)]],
'cast':[(x,0.305,y,0.465) for x,y in [(0.012,0.105),(0.11,0.21),(0.216,0.32),(0.327,0.45),(0.45,0.61),(0.61,0.79),(0.8,0.96)]]}
for group,boxes in groups.items():
 for i,box in enumerate(boxes): save(crop(c,box),f'lira/{group}_{i:02}',True)
for name,box in {'sage':(.01,.478,.13,.64),'smith':(.133,.478,.278,.64),'fragment':(.302,.506,.372,.625),'sentinel':(.58,.478,.70,.64),'syn':(.53,.64,.73,.835)}.items():
 save(clean(crop(c,box)),f'actors/{name}')
t=source('terrain')
for name,box in {'grass':(.093,.01,.172,.095),'stone':(.008,.008,.087,.095),'arch':(.005,.228,.16,.392),'banner':(.01,.4,.066,.51),'island':(.008,.518,.246,.611),'portal':(.134,.608,.234,.716),'gear':(.34,.729,.385,.775),'lever':(.455,.727,.501,.777),'hourglass':(.598,.814,.65,.876)}.items():
 save(crop(t,box),'terrain/'+name)
e=source('effects')
ys=[0,.104,.193,.272,.354,.425,.487,.578,.677,.75,.821,.904,1]
for r,name in enumerate(['clock','seal','dash','slash','pulse','enemy','burst','portal','gear','heal','hit','quest']):
 for col in range(8):
  save(clean(crop(e,(col/8+.004,ys[r]+.004,(col+1)/8-.004,ys[r+1]-.004))),f'effects/{name}_{col:02}')
print('Generated',len(list((root/'assets').rglob('*.png'))),'PNG assets from supplied artwork')
